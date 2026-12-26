# Article fixtures

Snapshots of the calls the pkgdown articles cannot make when the site builds: APIs a CI
runner cannot rely on and web scrapes. Each article shows the real
call, then reads its file here. `data-raw/article_fixtures.R` writes every file and this
table; refresh one with `Rscript data-raw/article_fixtures.R <article>/<name>`.
Limits: 200 KB a file, 2 MB in all.

| File | Call | Season | Taken | Package | KB |
|---|---|---|---|---|---|
| `border_bars/mbb_team_box.rds` | `hoopR::load_mbb_team_box(seasons = 2026)` | 2026 | 2026-11-09 | hoopR 3.1.0 | 126.9 |
| `border_bars/nfl_schedule.rds` | `nflreadr::load_schedules(2025)` | 2025 | 2026-11-09 | nflreadr 1.5.1 | 2.1 |
| `border_bars/wnba_player_box.rds` | `wehoop::load_wnba_player_box(2026)` | 2026 | 2026-11-09 | wehoop 3.0.0 | 24.9 |
| `cfb-viz/cfb_schedule.rds` | `cfbfastR::load_cfb_schedules(2025) (CFBD refused: the sportsdataverse-data cfb_schedules release)` | 2025 | 2026-11-09 | cfbfastR 3.0.0.9000 | 37.1 |
| `cfl-viz/espn.rds` | `site.api.espn.com: football/cfl/scoreboard?dates=2021 and 2022, football/nfl/scoreboard?dates=2015 to 2026` | 2021, 2022 | 2026-12-23 | jsonlite 2.1.0 | 10.5 |
| `cricket-national-teams-viz/espn.rds` | `site.api.espn.com: cricket/8604 standings; cricket/8604, 8623, 8044 and 8653 scoreboards (2026); basketball/{mens,womens}-olympics-basketball standings (2024); hockey/olympics-mens-ice-hockey standings (2026)` | 2026 | 2026-12-26 | jsonlite 2.0.0 | 4.1 |
| `euro-hockey-viz/more.rds` | `fastRhockey::del_standings(2026), and the same for icehl, eihl, metal, ha, liiga and nl` | 2026 | 2026-12-26 | fastRhockey 1.1.0 | 1.9 |
| `euro-hockey-viz/standings.rds` | `fastRhockey::shl_schedule(season = 2026), magnus_standings(phase_id = 560)` | 2026 | 2026-11-26 | fastRhockey 1.1.0 | 3.3 |
| `formula-1-viz/jolpica.rds` | `api.jolpi.ca: ergast/f1/{2014 to 2026}/results.json` | 2026 | 2026-12-23 | jsonlite 2.1.0 | 23.3 |
| `individual-sports-viz/espn.rds` | `site.api.espn.com: golf/pga/scoreboard?dates=2026, tennis/atp/rankings, mma/ufc/scoreboard?dates=20261212, racing/nascar-premier/standings?season=2026` | 2026 | 2026-12-23 | jsonlite 2.0.0 | 36.7 |
| `intl-basketball-viz/more.rds` | `twelve hoopR readers, listed in the article's `load-more` chunk` | 2026 | 2026-12-26 | hoopR 3.2.0 | 1.7 |
| `intl-basketball-viz/nbl.rds` | `site.api.espn.com: basketball/nbl/standings?season=2026` | 2026 | 2026-12-26 | jsonlite 2.0.0 | 0.7 |
| `intl-basketball-viz/standings.rds` | `hoopR::euroleague_standings("E", "E2025", round = 38), acb_standings(season = 2026), aba_standings(season = 2026), kbl_standings(season = 2026), bleague_standings(season = 2026)` | 2026 | 2026-11-26 | hoopR 3.2.0 | 3.0 |
| `intl-basketball-viz/wjbl.rds` | `wehoop::wjbl_team_standings(season_ids = "169")` | 2026 | 2026-12-26 | wehoop 3.1.0 | 0.7 |
| `junior-hockey-viz/hockeytech.rds` | `ohl_schedule(), whl_schedule(), qmjhl_schedule(season = 2026)` | 2026 | 2026-12-23 | fastRhockey 1.1.0 | 13.8 |
| `minor-hockey-viz/college.rds` | `site.api.espn.com: hockey/mens-college-hockey and hockey/womens-college-hockey standings` | 2027 | 2026-12-26 | jsonlite 2.0.0 | 1.9 |
| `minor-hockey-viz/hockeytech.rds` | `fastRhockey::pwhl_standings(season = 2026), ahl_standings(season = 2010 to 2019 and 2022 to 2026)` | 2026 | 2026-12-26 | fastRhockey 1.1.0 | 3.4 |
| `mlb-viz/mlb_stats_api.rds` | `baseballr::mlb_teams(), mlb_standings(league_id = "103,104"), mlb_schedule(), mlb_stats(player_pool = "All"), mlb_teams(season = 1901:2026)` | 2026 | 2026-10-05 | baseballr 2.0.0 | 13.1 |
| `mlb-viz/savant.rds` | `baseballr::statcast_leaderboards("expected_statistics", "exit_velocity_barrels"), statcast_search_batters()` | 2026 | 2026-10-05 | baseballr 2.0.0 | 5.9 |
| `new-team-sports-viz/espn.rds` | `site.api.espn.com: lacrosse/nll, australian-football/afl and volleyball/womens-college-volleyball standings?season=2026, australian-football/afl/scoreboard?dates=2026` | 2026 | 2026-12-23 | jsonlite 2.0.0 | 7.4 |
| `nhl-viz/nhl_api.rds` | `fastRhockey::nhl_standings(), nhl_records_franchise_season_results()` | 2026 | 2026-10-05 | fastRhockey 1.0.0 | 2.0 |
| `reactable-integration/espn_fpi.rds` | `cfbfastR::espn_ratings_fpi()` | 2025 | 2026-10-04 | cfbfastR 3.0.0 | 0.6 |
| `reactable-integration/nfl_schedule.rds` | `nflreadr::load_schedules(season)` | 2025 | 2026-11-24 | nflreadr 1.5.1 | 2.4 |
| `reactable-integration/nhl_skaters.rds` | `fastRhockey::nhl_stats_skaters(limit = 20)` | 2026 | 2026-10-04 | fastRhockey 1.0.0 | 0.8 |
| `recipe-mlb-run-differential/mlb_schedule.rds` | `baseballr::mlb_schedule(level_ids = "1"), mlb_teams(), mlb_standings(league_id = "103,104")` | 2026 | 2026-10-05 | baseballr 2.0.0 | 11.0 |
| `spring-minor-leagues-viz/standings.rds` | `site.api.espn.com standings: football/xfl, football/ufl, basketball/nba-development, baseball/college-baseball, baseball/college-softball; statsapi.mlb.com standings, leagues 112 and 117` | 2026 | 2026-12-26 | jsonlite 2.0.0 | 6.4 |
| `workflows/mlb_standings.rds` | `baseballr::mlb_teams(), mlb_standings(league_id = "103,104")` | 2026 | 2026-10-05 | baseballr 2.0.0 | 0.8 |
| `workflows/nhl_teams.rds` | `fastRhockey::nhl_stats_teams()` | 2026 | 2026-10-04 | fastRhockey 1.0.0 | 1.2 |

Total: 347.4 KB.
