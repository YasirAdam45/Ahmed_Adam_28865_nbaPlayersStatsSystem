# ---------------------------------------------------------------------------
# Name: Ahmed Adam | Student ID: 28865 | Group: B
# Project: NBA Players Stats System (Phase VII, innovation: Streamlit UI)
# The app only shows data and calls PL/SQL. Business rules (weekday/holiday
# block, validation, audit log) stay inside Oracle triggers and the package.
# ---------------------------------------------------------------------------
import os
import oracledb
import pandas as pd
import streamlit as st

# ===== CONFIG: fill these from DESC seasons / DESC teams / DESC nba_players_pkg =====
SCHEMA      = os.environ.get("ORA_SCHEMA", "AHMED_ADMIN")
SEASON_COL  = "season_year"   # column in SEASONS holding 1980..2026 (DESC seasons)
TEAM_COL    = "team_code"     # column in TEAMS holding LAL, GSW, ... (DESC teams)
ADD_PROC    = "nba_players_pkg.add_player_season_stat"
# keyword parameters of the procedure: {"parameter_name_in_oracle": form_value_key}
# Replace the names on the left with the real ones from DESC nba_players_pkg.
ADD_PARAMS  = {
    "p_player_id": "player_id",
    "p_season_id": "season_id",
    "p_team_id": "team_id",
    "p_games_played": "games_played",
    "p_points_per_game": "points_per_game",
}
# =====================================================================================

st.set_page_config(page_title="NBA Players Stats System", layout="wide")


def set_schema(conn, requested_tag):
    # Lets nba_app use AHMED_ADMIN's tables without a prefix; grants still decide access.
    conn.cursor().execute(f"ALTER SESSION SET CURRENT_SCHEMA = {SCHEMA}")


@st.cache_resource
def get_pool():
    # Credentials come from environment variables, never from the source code.
    return oracledb.create_pool(
        user=os.environ["ORA_USER"],
        password=os.environ["ORA_PASSWORD"],
        dsn=os.environ["ORA_DSN"],
        min=1, max=4,
        session_callback=set_schema,
    )


def query(sql, params=None):
    """Read-only helper: always uses bind variables, never string formatting."""
    with get_pool().acquire() as conn:
        cur = conn.cursor()
        cur.execute(sql, params or {})
        cols = [c[0].lower() for c in cur.description]
        return pd.DataFrame(cur.fetchall(), columns=cols)


st.title("NBA Players Stats System")
st.caption("Connected to the Oracle PDB. All rules are enforced in PL/SQL.")
tab_view, tab_cmp, tab_add, tab_audit = st.tabs(
    ["Browse seasons", "Compare players", "Add stat line", "Audit log"])

with tab_view:
    seasons = query(f"SELECT season_id, {SEASON_COL} AS season FROM seasons ORDER BY {SEASON_COL} DESC")
    label = st.selectbox("Season", seasons["season"].tolist())
    sid = int(seasons.loc[seasons["season"] == label, "season_id"].iloc[0])
    df = query(
        f"""SELECT p.player_name, t.{TEAM_COL} AS team, s.games_played,
                   s.points_per_game, s.assists_per_game, s.rebounds_per_game,
                   s.fg_pct, s.player_efficiency_rating AS per
              FROM player_season_stats s
              JOIN players p ON p.player_id = s.player_id
              JOIN teams   t ON t.team_id   = s.team_id
             WHERE s.season_id = :sid
             ORDER BY s.points_per_game DESC NULLS LAST
             FETCH FIRST 25 ROWS ONLY""",
        {"sid": sid})
    st.dataframe(df, use_container_width=True)

with tab_cmp:
    names = query("SELECT DISTINCT player_name FROM players ORDER BY player_name")["player_name"].tolist()
    c1, c2 = st.columns(2)
    a = c1.selectbox("Player A", names, key="a")
    b = c2.selectbox("Player B", names, index=min(1, len(names) - 1), key="b")
    cmp_df = query(
        f"""SELECT p.player_name, se.{SEASON_COL} AS season,
                   s.points_per_game, s.player_efficiency_rating AS per
              FROM player_season_stats s
              JOIN players p  ON p.player_id  = s.player_id
              JOIN seasons se ON se.season_id = s.season_id
             WHERE p.player_name IN (:a, :b)
             ORDER BY se.{SEASON_COL}""",
        {"a": a, "b": b})
    if not cmp_df.empty:
        st.line_chart(cmp_df.pivot_table(index="season", columns="player_name",
                                         values="points_per_game", aggfunc="mean"))
    st.dataframe(cmp_df, use_container_width=True)

with tab_add:
    st.write(f"Submitting calls `{ADD_PROC}`. On a weekday or holiday the Phase VI trigger denies it.")
    with st.form("add_stat"):
        player_id = st.number_input("Player ID", min_value=1, step=1)
        season_id = st.number_input("Season ID", min_value=1, step=1)
        team_id = st.number_input("Team ID", min_value=1, step=1)
        games_played = st.number_input("Games played", 0, 82, 60)
        points_per_game = st.number_input("Points per game", 0.0, 60.0, 15.0)
        go = st.form_submit_button("Submit")
    if go:
        values = dict(player_id=int(player_id), season_id=int(season_id), team_id=int(team_id),
                      games_played=int(games_played), points_per_game=float(points_per_game))
        try:
            with get_pool().acquire() as conn:
                cur = conn.cursor()
                cur.callproc(ADD_PROC, keyword_parameters={k: values[v] for k, v in ADD_PARAMS.items()})
                conn.commit()
            st.success("Stat line saved.")
        except oracledb.DatabaseError as e:
            # Trigger / package errors (ORA-20xxx) are shown as a clear message.
            st.error(str(e).split("\n")[0])

with tab_audit:
    st.subheader("Rule attempts (ALLOWED / DENIED)")
    st.dataframe(query("""SELECT log_id, db_user, attempt_time, table_name, operation, result, reason
                            FROM rule_audit_log ORDER BY attempt_time DESC FETCH FIRST 50 ROWS ONLY"""),
                 use_container_width=True)
    st.subheader("Data changes")
    st.dataframe(query("""SELECT audit_id, table_name, operation, record_id, changed_by, changed_at
                            FROM stat_audit_log ORDER BY changed_at DESC FETCH FIRST 50 ROWS ONLY"""),
                 use_container_width=True)
