"""
Phase II - data quality report (counts only, nothing is fixed here).
Author: Ahmed Adam | Student ID: 28865 | Project: NBA Players Stats System
Usage:  python data/quality_check.py        (run from the repository root)
"""
import pandas as pd

P_FILE = "data/raw/player_season_stats.csv"
T_FILE = "data/raw/team_season_records.csv"


def compute(p_file=P_FILE, t_file=T_FILE):
    p = pd.read_csv(p_file)
    t = pd.read_csv(t_file)
    q = {}
    q["p_rows"], q["p_cols"] = p.shape
    q["t_rows"], q["t_cols"] = t.shape
    q["p_missing"] = int(p.isna().sum().sum())
    q["t_missing"] = int(t.isna().sum().sum())
    q["p_text_numbers"] = int(sum(p[c].dtype == object for c in p.columns
                                  if c not in ("player_id", "player_name", "team", "position")))
    q["p_full_dups"] = int(p.duplicated().sum())
    q["t_full_dups"] = int(t.duplicated().sum())

    # ---- player identity
    q["p_distinct_ids"] = p.player_id.nunique()
    q["p_distinct_names"] = p.player_name.nunique()
    q["p_id_name_pairs"] = p.groupby(["player_id", "player_name"]).ngroups
    q["p_names_many_ids"] = int((p.groupby("player_name").player_id.nunique() > 1).sum())
    ids_many_names = p.groupby("player_id").player_name.nunique()
    q["p_ids_many_names"] = int((ids_many_names > 1).sum())
    shared = ids_many_names[ids_many_names > 1].index[0]
    s = p[p.player_id == shared]
    q["shared_id"] = shared
    q["shared_rows"] = len(s)
    q["shared_names"] = s.player_name.nunique()
    q["shared_not_legend_rows"] = int((s.is_legend == 0).sum())
    q["shared_not_legend_names"] = sorted(s[s.is_legend == 0].player_name.unique())
    q["dup_key_excess"] = int(p.duplicated(["player_id", "season", "team"]).sum())
    d = p[p.duplicated(["player_id", "season", "team"], keep=False)]
    q["dup_key_groups"] = d.groupby(["player_id", "season", "team"]).ngroups
    q["dup_key_rows"] = len(d)
    q["dup_id_season_excess"] = int(p.duplicated(["player_id", "season"]).sum())
    q["dup_pair_season_team"] = int(p.duplicated(["player_id", "player_name", "season", "team"]).sum())
    q["names_shared_with_other_ids"] = sorted(set(s.player_name) & set(p[p.player_id != shared].player_name))

    # ---- trades, positions, franchises (using the repaired player identity)
    g = p.groupby(["player_id", "player_name"])
    q["players_total"] = g.ngroups
    q["players_multi_team_season"] = int((p.groupby(["player_id", "player_name", "season"]).team.nunique() > 1).sum())
    q["players_multi_team_career"] = int((g.team.nunique() > 1).sum())
    q["players_multi_position"] = int((g.position.nunique() > 1).sum())
    q["players_multi_legend"] = int((g.is_legend.nunique() > 1).sum())
    q["tot_rows"] = int(p.team.isin(["TOT", "2TM", "3TM"]).sum())
    q["p_team_codes"] = p.team.nunique()
    q["t_team_codes"] = t.team_id.nunique()
    q["codes_only_in_p"] = sorted(set(p.team) - set(t.team_id))
    q["codes_only_in_t"] = sorted(set(t.team_id) - set(p.team))
    q["team_name_variants"] = int((t.groupby("team_id").team_name.nunique() > 1).sum())
    q["team_div_variants"] = int((t.groupby("team_id").division.nunique() > 1).sum())
    q["division_conf_variants"] = int((t.groupby("division").conference.nunique() > 1).sum())
    q["positions"] = p.position.value_counts().to_dict()
    q["seasons_min"], q["seasons_max"] = int(p.season.min()), int(p.season.max())
    q["seasons_n"] = p.season.nunique()
    q["seasons_match"] = set(p.season) == set(t.season)
    q["teams_per_season"] = [int(x) for x in sorted(t.groupby("season").size().unique())]
    q["eras"] = t.drop_duplicates("season").era.nunique()
    q["eras_per_season"] = int(t.groupby("season").era.nunique().max())

    # ---- impossible values
    q["gp_gt_82"] = int((p.games_played > 82).sum())
    q["gp_lt_1"] = int((p.games_played < 1).sum())
    q["min_neg"] = int((p.minutes_per_game < 0).sum())
    q["min_gt_48"] = int((p.minutes_per_game > 48).sum())
    q["pct_out_of_range"] = int(sum(((p[c] < 0) | (p[c] > 1)).sum() for c in ("fg_pct", "fg3_pct", "ft_pct")))
    q["salary_le_0"] = int((p.salary_million_usd <= 0).sum())
    q["ws_neg"] = int((p.win_shares < 0).sum())
    q["age_min"], q["age_max"] = int(p.age.min()), int(p.age.max())
    bad = 0
    for _, d_ in g:
        d_ = d_.sort_values("season")
        if ((d_.age.diff().dropna()) != (d_.season.diff().dropna())).any():
            bad += 1
    q["age_inconsistent_players"] = bad
    for c in ("mvp_award", "all_star", "all_nba", "dpoy_award", "is_legend"):
        q[c + "_ones"] = int(p[c].sum())
        q[c + "_bad"] = int((~p[c].isin([0, 1])).sum())
    q["allnba_without_allstar"] = int(((p.all_nba == 1) & (p.all_star == 0)).sum())

    # ---- team file
    q["t_dup_key"] = int(t.duplicated(["season", "team_id"]).sum())
    q["t_wl_not_82"] = int(((t.wins + t.losses) != 82).sum())
    calc = (t.wins / (t.wins + t.losses)).round(3)
    q["winpct_mismatch"] = int(((calc - t.win_pct).abs() > 0.0015).sum())
    q["winpct_max_gap"] = round(float((calc - t.win_pct).abs().max()), 3)
    q["net_mismatch"] = int(((t.offensive_rating - t.defensive_rating - t.net_rating).abs() > 0.0501).sum())
    q["po_without_flag"] = int(((t.made_playoffs == 0) & (t.playoff_wins > 0)).sum())
    champs = t.groupby("season").won_championship.sum()
    q["seasons_0_champ"] = int((champs == 0).sum())
    q["seasons_1_champ"] = int((champs == 1).sum())
    q["seasons_gt1_champ"] = int((champs > 1).sum())
    q["champ_seasons"] = [int(s_) for s_ in champs[champs == 1].index]
    q["att_at_cap"] = int((t.home_attendance_avg == 20000).sum())
    q["payroll_min"], q["payroll_max"] = float(t.payroll_million_usd.min()), float(t.payroll_million_usd.max())
    q["sal_min"], q["sal_max"] = float(p.salary_million_usd.min()), float(p.salary_million_usd.max())
    return q


if __name__ == "__main__":
    for k, v in compute().items():
        print(f"{k:32s} {v}")
