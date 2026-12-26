# Snapshots for the pkgdown articles' calls that cannot run when the site builds: APIs a CI
# runner cannot rely on (the MLB and NHL stats APIs, Baseball Savant, ESPN's) and web scrapes.
# Each function runs the article's own code for that step, keeps the rows and columns the
# article goes on to use, and returns them with the call it made. The runner saves each one as
# vignettes/fixtures/<article>/<name>.rds, stamped with the date and the package version, and
# rewrites vignettes/fixtures/README.md from what is on disk.
#
# Run from the package root:
#   Rscript data-raw/article_fixtures.R                        # every fixture
#   Rscript data-raw/article_fixtures.R mlb-viz/mlb_stats_api  # one (names: see `fixtures`)
#
# Limits: 200 KB a file, 2 MB in all; .rds only (qs does not build on R 4.6).

pkgload::load_all(quiet = TRUE)
library(dplyr, warn.conflicts = FALSE)

# the season rules the articles use (see each article's load chunk); mlb-viz and nhl-viz pin
# their season instead
this_year <- function() as.integer(format(Sys.Date(), "%Y"))
before <- function(md) format(Sys.Date(), "%m-%d") < md

fx_mlb_viz <- function() {
  # mlb-viz, chunk load-data (the MLB Stats API calls)
  season <- 2026
  teams <- baseballr::mlb_teams(season = season, sport_ids = 1) |>
    select(team_id, abbreviation = team_abbreviation, team_name = team_full_name, division = division_name)
  standings <- baseballr::mlb_standings(season = season, league_id = "103,104") |>
    transmute(
      team_id = team_records_team_id,
      rank = as.integer(team_records_division_rank),
      w = team_records_wins,
      l = team_records_losses,
      gb = team_records_games_back,
      wc_gb = team_records_wild_card_games_back,
      rs = team_records_runs_scored,
      ra = team_records_runs_allowed,
      diff = team_records_run_differential,
      strk = team_records_streak_streak_code,
      clinch = team_records_clinch_indicator
    ) |>
    inner_join(teams, by = "team_id")
  games <- baseballr::mlb_schedule(season = season, level_ids = "1") |>
    filter(game_type == "R", status_detailed_state %in% c("Final", "Completed Early")) |>
    transmute(
      game_pk,
      date = as.Date(official_date),
      home_id = teams_home_team_id,
      away_id = teams_away_team_id,
      home_score = teams_home_score,
      away_score = teams_away_score
    )
  hitters <- baseballr::mlb_stats(
    stat_type = "season", stat_group = "hitting", season = season, player_pool = "All",
    sort_stat = "homeRuns", order = "desc", limit = 40
  ) |>
    select(player_id, player = player_full_name, team_id, games_played, home_runs)
  # nine franchises that moved, by Stats API team id: every season's name and abbreviation
  moved <- c(133, 144, 119, 137, 110, 142, 140, 120, 158)
  identities <- lapply(1901:season, \(s) baseballr::mlb_teams(season = s, sport_ids = 1)) |>
    bind_rows() |>
    filter(team_id %in% moved) |>
    select(team_id, season, name = team_full_name, abbreviation = team_abbreviation)
  stopifnot(
    nrow(standings) == 30, !anyNA(standings$division), nrow(games) == 2430,
    nrow(hitters) == 40, setequal(identities$team_id, moved)
  )
  list(
    season = season,
    standings = standings,
    games = games,
    hitters = hitters,
    identities = identities,
    call = paste(
      'baseballr::mlb_teams(), mlb_standings(league_id = "103,104"), mlb_schedule(),',
      'mlb_stats(player_pool = "All"), mlb_teams(season = 1901:2026)'
    ),
    package = "baseballr"
  )
}

fx_mlb_viz_savant <- function() {
  # mlb-viz, chunk load-savant (the Baseball Savant calls)
  season <- 2026
  team_xstats <- baseballr::statcast_leaderboards(
    leaderboard = "expected_statistics", year = season, player_type = "batter-team"
  ) |>
    select(team_id, woba, est_woba)
  contact <- baseballr::statcast_leaderboards(
    leaderboard = "exit_velocity_barrels", year = season, player_type = "batter"
  ) |>
    select(player_id, name = `last_name, first_name`, attempts, avg_hit_speed, brl_percent)
  # every home run the season's home run leader(s) hit, with Statcast's hit coordinates
  hitters <- baseballr::mlb_stats(
    stat_type = "season", stat_group = "hitting", season = season, player_pool = "All",
    sort_stat = "homeRuns", order = "desc", limit = 40
  )
  leaders <- hitters$player_id[hitters$home_runs == max(hitters$home_runs)]
  homers <- lapply(leaders, \(id) {
    baseballr::statcast_search_batters(paste0(season, "-03-01"), paste0(season, "-10-01"), batterid = id)
  }) |>
    bind_rows() |>
    filter(events == "home_run", game_type == "R") |>
    select(batter, game_date, hc_x, hc_y, hit_distance_sc, launch_speed)
  stopifnot(
    nrow(team_xstats) == 30, nrow(contact) > 100,
    all(table(homers$batter) == max(hitters$home_runs))
  )
  list(
    season = season,
    team_xstats = team_xstats,
    contact = contact,
    homers = homers,
    call = paste(
      'baseballr::statcast_leaderboards("expected_statistics", "exit_velocity_barrels"),',
      "statcast_search_batters()"
    ),
    package = "baseballr"
  )
}

fx_nhl_viz <- function() {
  # nhl-viz, chunk load-api (api-web.nhle.com and records.nhl.com)
  season <- 2026
  standings <- fastRhockey::nhl_standings(date = "2026-04-16") |>
    select(
      team_abbr, team_name, conference_name, division_name, division_sequence, games_played,
      wins, losses, ot_losses, points, point_pctg, regulation_wins, goals_for, goals_against,
      goal_differential, streak_code, streak_count
    )
  # one franchise's every season: the Winnipeg Jets (1979), the Coyotes, Utah
  lineage <- fastRhockey::nhl_records_franchise_season_results() |>
    filter(game_type_id == 2, team_id %in% c(33, 27, 53, 59, 68), season_id <= 20252026) |>
    select(season_id, team_id, tri_code, team_name, games_played, points)
  stopifnot(
    nrow(standings) == 32, all(standings$games_played == 82),
    nrow(lineage) == 46, !anyDuplicated(lineage$season_id)
  )
  list(
    season = season,
    standings = standings,
    lineage = lineage,
    call = "fastRhockey::nhl_standings(), nhl_records_franchise_season_results()",
    package = "fastRhockey"
  )
}

fx_reactable_fpi <- function() {
  # reactable-integration, chunk cfb-data
  cfb_season <- this_year() - before("12-15")
  cfb_fpi <- cfbfastR::espn_ratings_fpi(year = cfb_season) |>
    mutate(fpi = as.numeric(fpi)) |>
    arrange(desc(fpi)) |>
    select(team = team_abbreviation, fpi, w, l) |>
    slice_head(n = 25)
  stopifnot(nrow(cfb_fpi) == 25, !anyNA(cfb_fpi$fpi))
  list(cfb_season = cfb_season, cfb_fpi = cfb_fpi, call = "cfbfastR::espn_ratings_fpi()", package = "cfbfastR")
}

fx_reactable_nhl <- function() {
  # reactable-integration, chunk nhl-data
  nhl_season <- this_year() - before("04-20")
  nhl_skaters <- fastRhockey::nhl_stats_skaters(season = paste0(nhl_season - 1, nhl_season), limit = 20) |>
    mutate(team = sub(".*,\\s*", "", team_abbrevs)) |>
    select(skater_full_name, team, player_id, goals, assists, points)
  stopifnot(nrow(nhl_skaters) == 20)
  list(
    nhl_season = nhl_season, nhl_skaters = nhl_skaters,
    call = "fastRhockey::nhl_stats_skaters(limit = 20)", package = "fastRhockey"
  )
}

fx_reactable_nfl <- function() {
  # reactable-integration, chunk nfl-data (a GitHub release read; a failed read returns an empty frame)
  season <- this_year() - 1 - before("01-15")
  schedule <- nflreadr::load_schedules(season) |>
    select(game_type, week, home_team, away_team, home_score, away_score, result)
  stopifnot(sum(schedule$game_type == "REG" & !is.na(schedule$result)) >= 272)
  list(season = season, schedule = schedule, call = "nflreadr::load_schedules(season)", package = "nflreadr")
}

fx_workflows_mlb <- function() {
  # workflows, chunk mlb-workflow-data (steps 1 and 2)
  mlb_season <- this_year() - before("10-05")
  teams <- baseballr::mlb_teams(season = mlb_season, sport_ids = 1) |>
    select(team_id, team_abbreviation, team_name = team_full_name)
  standings <- baseballr::mlb_standings(season = mlb_season, league_id = "103,104") |>
    transmute(
      team_id = team_records_team_id,
      wins = team_records_wins,
      losses = team_records_losses,
      win_pct = as.numeric(team_records_winning_percentage)
    ) |>
    inner_join(teams, by = "team_id") |>
    slice_max(win_pct, n = 15, with_ties = FALSE) |>
    mutate(rank = row_number(), logo = team_abbreviation) |>
    select(rank, logo, team_name, wins, losses, win_pct)
  stopifnot(nrow(standings) == 15)
  list(
    mlb_season = mlb_season, standings = standings,
    call = 'baseballr::mlb_teams(), mlb_standings(league_id = "103,104")', package = "baseballr"
  )
}

fx_workflows_nhl <- function() {
  # workflows, chunk nhl-workflow-data (step 1)
  nhl_season <- this_year() - before("04-20")
  nhl_teams <- fastRhockey::nhl_stats_teams(season = paste0(nhl_season - 1, nhl_season)) |>
    select(team_full_name, goals_for_per_game, goals_against_per_game, point_pct)
  stopifnot(nrow(nhl_teams) >= 32)
  list(nhl_season = nhl_season, nhl_teams = nhl_teams, call = "fastRhockey::nhl_stats_teams()", package = "fastRhockey")
}

fx_recipe_mlb <- function() {
  # recipe-mlb-run-differential, chunk data (a finished season, so the season is pinned)
  season <- 2026
  schedule <- baseballr::mlb_schedule(season = season, level_ids = "1") |>
    filter(game_type == "R") |>
    select(
      game_pk, official_date, status_coded_game_state,
      teams_home_team_id, teams_away_team_id, teams_home_score, teams_away_score
    )
  teams <- baseballr::mlb_teams(season = season, sport_ids = 1) |>
    select(team_id, team_abbreviation)
  official <- baseballr::mlb_standings(season = season, league_id = "103,104") |>
    transmute(team_id = team_records_team_id, run_differential = team_records_run_differential)
  stopifnot(nrow(teams) == 30, nrow(official) == 30, nrow(schedule) >= 2430)
  list(
    season = season, schedule = schedule, teams = teams, official = official,
    call = 'baseballr::mlb_schedule(level_ids = "1"), mlb_teams(), mlb_standings(league_id = "103,104")',
    package = "baseballr"
  )
}

fx_cfb_viz <- function() {
  # cfb-viz, chunk schedule (CollegeFootballData.com game info; a finished season, so pinned); also
  # read by recipe-cfb-conference-table and schedule_matrix, which load the same 2025 schedule. CFBD
  # caps a key's calls a month and answers HTTP 429 with an empty frame once they are spent; then
  # this reads sportsdataverse-data's cfb_schedules release, the same cfbd_game_info() columns
  season <- 2025
  schedule <- cfbfastR::load_cfb_schedules(season)
  call <- "cfbfastR::load_cfb_schedules(2025)"
  if (!nrow(schedule)) {
    tmp <- tempfile(fileext = ".rds")
    utils::download.file(
      sprintf("https://github.com/sportsdataverse/sportsdataverse-data/releases/download/cfb_schedules/cfb_schedules_%d.rds", season),
      tmp, mode = "wb", quiet = TRUE
    )
    schedule <- readRDS(tmp)
    call <- paste(call, "(CFBD refused: the sportsdataverse-data cfb_schedules release)")
  }
  schedule <- schedule |>
    select(
      week, season_type, start_date, completed, conference_game, neutral_site, notes,
      home_team, home_conference, home_division, home_points,
      away_team, away_conference, away_division, away_points
    )
  stopifnot(nrow(schedule) > 3000, sum(grepl("National Championship", schedule$notes)) == 1)
  list(season = season, schedule = schedule, call = call, package = "cfbfastR")
}

fx_border_bars_mbb <- function() {
  # border_bars, chunk load-box (a GitHub release read; a 5xx returns an empty frame)
  season <- 2026
  box <- hoopR::load_mbb_team_box(seasons = season) |>
    select(
      game_id, season_type, game_date_time, team_id, opponent_team_id, team_home_away, team_winner, team_score,
      field_goals_made, field_goals_attempted, three_point_field_goals_made, three_point_field_goals_attempted,
      free_throws_made, free_throws_attempted, offensive_rebounds, defensive_rebounds, total_turnovers
    )
  stopifnot(nrow(box) > 10000, any(box$season_type == 3))
  list(season = season, box = box, call = "hoopR::load_mbb_team_box(seasons = 2026)", package = "hoopR")
}

fx_border_bars_wnba <- function() {
  # border_bars, chunk load-player-box
  season <- 2026
  player_box <- wehoop::load_wnba_player_box(season) |>
    filter(season_type == 2, !did_not_play) |>
    select(
      season_type, did_not_play, athlete_id, athlete_display_name, team_abbreviation, game_date,
      points, field_goals_made, field_goals_attempted
    )
  stopifnot(nrow(player_box) > 5000)
  list(season = season, player_box = player_box, call = "wehoop::load_wnba_player_box(2026)", package = "wehoop")
}

fx_border_bars_nfl <- function() {
  # border_bars, chunk load-schedule
  season <- 2025
  schedule <- nflreadr::load_schedules(season) |>
    select(week, game_type, home_team, away_team, home_score, away_score)
  stopifnot(nrow(schedule) >= 285, any(schedule$game_type == "SB"))
  list(season = season, schedule = schedule, call = "nflreadr::load_schedules(2025)", package = "nflreadr")
}

fx_intl_basketball <- function() {
  # intl-basketball-viz, chunk load-api: five leagues' 2025-26 final regular-season standings
  # (acb, kbl, aba and bleague take the season's END year; the EuroLeague's code its start year)
  euroleague <- hoopR::euroleague_standings(competition_code = "E", season_code = "E2025", round = 38) |>
    select(position, club_code, club_name, games_won, games_lost, points_for, points_against, points_difference)
  acb <- hoopR::acb_standings(season = 2026) |>
    filter(season == 2026) |>
    select(position, club_id, team, wins, losses, points_for, points_against)
  aba <- hoopR::aba_standings(season = 2026) |>
    filter(table == "Regular Season 2025/26") |>
    select(rank, team_id, team_name, wins, losses, point_diff)
  kbl <- hoopR::kbl_standings(season = 2026) |>
    filter(season == 2026) |>
    select(rank, team_code, team_name, wins, losses, win_rate)
  bleague <- hoopR::bleague_standings(season = 2026, tab = 1) |>
    filter(section_en %in% c("East", "West")) |>
    select(conference = section_en, rank, team_id, team, wins, losses, win_pct, games_behind, point_diff)
  stopifnot(
    nrow(euroleague) == 20, all(euroleague$games_won + euroleague$games_lost == 38),
    nrow(acb) == 18, all(acb$wins + acb$losses == 34),
    nrow(aba) >= 14, nrow(kbl) == 10, all(kbl$wins + kbl$losses == 54), nrow(bleague) == 26
  )
  list(
    season = 2026,
    euroleague = euroleague, acb = acb, aba = aba, kbl = kbl, bleague = bleague,
    call = paste(
      'hoopR::euroleague_standings("E", "E2025", round = 38), acb_standings(season = 2026),',
      "aba_standings(season = 2026), kbl_standings(season = 2026), bleague_standings(season = 2026)"
    ),
    package = "hoopR"
  )
}

fx_euro_hockey <- function() {
  # euro-hockey-viz, chunk load-api: every 2025-26 SHL regular-season game, and the final Ligue
  # Magnus table (shl_standings() returns an empty table for 2025-26, so the article builds the
  # SHL table from the games)
  shl_games <- fastRhockey::shl_schedule(season = 2026) |>
    filter(state == "post-game") |>
    transmute(
      date = as.Date(start_date_time),
      home = home_team_names_code, away = away_team_names_code,
      home_name = home_team_names_long, away_name = away_team_names_long,
      home_score = home_team_score, away_score = away_team_score, overtime, shootout
    )
  magnus <- fastRhockey::magnus_standings(phase_id = 560) |> # the 2025-26 regular season
    select(rank, team_id, team, games_played, wins, ot_wins, ot_losses, losses, points, goals_for, goals_against)
  stopifnot(nrow(shl_games) == 364, nrow(magnus) == 12, all(magnus$games_played == 44))
  list(
    season = 2026,
    shl_games = shl_games, magnus = magnus,
    call = "fastRhockey::shl_schedule(season = 2026), magnus_standings(phase_id = 560)",
    package = "fastRhockey"
  )
}

fx_intl_more <- function() {
  # intl-basketball-viz, chunk load-more: the 2025-26 regular-season records of eleven more leagues.
  # `team_id` is each league's id in the team index; its column in the reader differs, see the article.
  record <- function(d, league, id, wins, losses) {
    tibble(league = league, team_id = as.character(d[[id]]), wins = d[[wins]], losses = d[[losses]])
  }
  # the Serie A table numbers clubs per season; the index has the club id
  lba <- hoopR::lba_standings(championship_id = 596, round = 30) |>
    inner_join(select(hoopR::lba_teams(2026), team_id, club_id), by = "team_id")
  # the BNXT table numbers entries per competition; `uu_team_id` is the team
  bnxt <- hoopR::sportpress_standings(competition_id = 24, phase_id = 169) |>
    inner_join(select(hoopR::sportpress_competition_teams(24), competition_team_id, uu_team_id), by = "competition_team_id")
  more <- bind_rows(
    record(hoopR::scb_standings(league = "bbl", season = 2026), "bbl", "team_id", "total_victories", "total_losses"),
    record(bnxt, "bnxt", "uu_team_id", "win", "loss"),
    record(hoopR::cebl_standings(2026), "cebl", "team_id", "wins", "losses"),
    record(hoopR::sportality_standings(hoopR::sportality_ssgt_uuid(2026)), "dbl", "team_id", "w", "l"),
    record(hoopR::ibba_teams(2026), "ibba", "team_uid", "wins", "losses"),
    record(lba, "lba", "club_id", "wins", "defeats"),
    record(hoopR::nbl_rosetta_standings(2026), "nbl_au", "team_id", "won", "lost"),
    record(hoopR::pleague_standings(2026), "plg", "team_id", "wins", "losses"),
    record(hoopR::tpbl_standings(division_id = 9), "tpbl", "team_id", "won", "lost"),
    record(hoopR::vtb_infobasket_standings(comp_id = 50720), "vtb", "team_id", "won", "lost"),
    record(hoopR::nbl_rosetta_standings(2026, org = "wnbl"), "wnbl", "team_id", "won", "lost")
  ) |>
    mutate(wins = as.integer(wins), losses = as.integer(losses))
  # the East Asia Super League's current season: its field changes every year, and the index has this one
  easl <- hoopR::easl_standings(2027) |>
    transmute(pool = pool_name, team_id, team = team_name, wins, losses, point_difference)
  stopifnot(
    nrow(easl) == 12,
    n_distinct(more$league) == 11, !anyNA(more), !anyDuplicated(more[c("league", "team_id")]),
    # every league's wins equal its losses
    summarise(more, d = sum(wins) - sum(losses), .by = league)$d == 0
  )
  list(
    season = 2026, more = more, easl = easl,
    call = "twelve hoopR readers, listed in the article's `load-more` chunk",
    package = "hoopR"
  )
}

fx_intl_women <- function() {
  # intl-basketball-viz, chunk load-wjbl: the W.League (Japan) 2025-26 Premier regular season
  wjbl <- wehoop::wjbl_team_standings(season_ids = "169") |>
    transmute(position = as.integer(position), team_id = as.character(team_id), team = season_team_name,
      wins = as.integer(wins), losses = as.integer(losses)
    )
  stopifnot(nrow(wjbl) == 8, sum(wjbl$wins) == sum(wjbl$losses))
  list(season = 2026, wjbl = wjbl, call = 'wehoop::wjbl_team_standings(season_ids = "169")', package = "wehoop")
}

fx_intl_espn <- function() {
  # intl-basketball-viz, chunk load-nbl: Australia's NBL in ESPN's public JSON, with ESPN's team ids
  page <- jsonlite::fromJSON(
    "https://site.api.espn.com/apis/v2/sports/basketball/nbl/standings?season=2026",
    simplifyVector = FALSE
  )
  nbl <- bind_rows(lapply(page$standings$entries, \(entry) {
    stat <- \(name) Find(\(s) identical(s$name, name), entry$stats)$value
    tibble(
      team_id = entry$team$id, team = entry$team$displayName, wins = stat("wins"), losses = stat("losses"),
      ppg = stat("avgPointsFor"), opp_ppg = stat("avgPointsAgainst")
    )
  }))
  stopifnot(nrow(nbl) == 10, all(nbl$wins + nbl$losses == 33))
  list(
    season = 2026, nbl = nbl,
    call = "site.api.espn.com: basketball/nbl/standings?season=2026", package = "jsonlite"
  )
}

fx_euro_hockey_more <- function() {
  # euro-hockey-viz, chunk load-more: the final 2025-26 regular-season tables of seven more leagues
  esports <- function(d, league) {
    transmute(d,
      league = league, team_id = as.character(team_id), team = name, games = as.integer(games),
      goals_for = as.integer(score1), goals_against = as.integer(score2)
    )
  }
  # HockeyAllsvenskan's table spells three clubs' codes differently from the index
  ha_codes <- c(MORA = "MIK", "\u00d6IK" = "OSIK", NVIF = "NYB")
  more <- bind_rows(
    esports(fastRhockey::del_standings(2026), "del"),
    esports(fastRhockey::icehl_standings(2026), "icehl"),
    esports(fastRhockey::eihl_standings(2026), "eihl"),
    esports(fastRhockey::metal_standings(2026), "metal"),
    transmute(fastRhockey::ha_standings(2026),
      league = "ha", team_id = coalesce(unname(ha_codes[team_code]), team_code), team = team_code,
      games = as.integer(games_played), goals_for = as.integer(goals), goals_against = as.integer(goals_against)
    ),
    transmute(filter(fastRhockey::liiga_standings(2026), tournament == "runkosarja"),
      league = "liiga", team_id = as.character(team_id), team = team_name,
      games = as.integer(games), goals_for = as.integer(goals), goals_against = as.integer(goals_against)
    ),
    transmute(fastRhockey::nl_standings(2026),
      league = "nl", team_id = as.character(team_id), team = name,
      games = as.integer(gp), goals_for = as.integer(g), goals_against = as.integer(ga)
    )
  )
  stopifnot(
    n_distinct(more$league) == 7, !anyNA(more), !anyDuplicated(more[c("league", "team_id")]),
    # a finished season: every team of a league has played as often
    summarise(more, n = n_distinct(games), .by = league)$n == 1
  )
  list(
    season = 2026, more = more,
    call = "fastRhockey::del_standings(2026), and the same for icehl, eihl, metal, ha, liiga and nl",
    package = "fastRhockey"
  )
}

fx_individual_sports <- function() {
  # individual-sports-viz, chunk load-espn: ESPN's public JSON for golf, tennis, UFC and NASCAR
  season <- 2026
  espn <- function(path) {
    jsonlite::fromJSON(paste0("https://site.api.espn.com/apis/", path), simplifyVector = FALSE)
  }
  # a round's score against par: "-3", "+2", "E" for even; "-" or nothing when it was not played
  to_par <- function(player, round) {
    line <- Filter(\(l) l$period == round && !isTRUE(l$isPlayoff), player$linescores)
    score <- if (length(line)) line[[1]]$displayValue %||% NA else NA
    suppressWarnings(as.integer(if (identical(score, "E")) 0 else score))
  }
  golf <- espn(paste0("site/v2/sports/golf/pga/scoreboard?dates=", season))$events |>
    lapply(\(event) {
      lapply(event$competitions[[1]]$competitors, \(p) {
        tibble(
          event = event$name, order = p$order, player_id = p$id, player = p$athlete$displayName,
          r1 = to_par(p, 1), r2 = to_par(p, 2), r3 = to_par(p, 3), r4 = to_par(p, 4)
        )
      }) |> bind_rows()
    }) |>
    bind_rows(.id = "event_no")
  ranking <- espn("site/v2/sports/tennis/atp/rankings")$rankings[[1]]
  atp <- lapply(ranking$ranks[1:10], \(r) {
    tibble(player_id = r$athlete$id, player = r$athlete$displayName, points = r$points, flag = r$athlete$flag)
  }) |> bind_rows()
  card <- espn("site/v2/sports/mma/ufc/scoreboard?dates=20261212")$events[[1]]
  ufc <- lapply(rev(tail(card$competitions, 5)), \(bout) {
    won <- vapply(bout$competitors, \(p) p$winner, logical(1))
    winner <- bout$competitors[[which(won)]]
    loser <- bout$competitors[[which(!won)]]
    detail <- vapply(bout$details, \(d) d$type$text, character(1))
    tibble(
      weight = bout$type$abbreviation,
      winner_id = winner$id, winner = winner$athlete$displayName,
      loser_id = loser$id, loser = loser$athlete$displayName,
      result = sub("Unofficial Winner ", "", grep("Unofficial Winner", detail, value = TRUE)[1]),
      round = bout$status$period, time = bout$status$displayClock
    )
  }) |> bind_rows()
  entries <- espn(paste0("v2/sports/racing/nascar-premier/standings?season=", season))$children[[1]]$standings$entries
  cup <- lapply(entries, \(e) {
    stat <- \(name) Find(\(s) identical(s$name, name), e$stats)$value
    tibble(
      driver_id = e$athlete$id, driver = e$athlete$displayName,
      rank = stat("rank"), wins = stat("wins"), top5 = stat("top5"), top10 = stat("top10")
    )
  }) |>
    bind_rows() |>
    filter(rank <= 10) |>
    arrange(rank)
  stopifnot(n_distinct(golf$event_no) >= 45, nrow(atp) == 10, nrow(ufc) == 5, nrow(cup) == 10)
  list(
    season = season, golf = golf, atp = atp, atp_date = as.Date(ranking$update), ufc = ufc, ufc_card = card$name, cup = cup,
    call = paste(
      "site.api.espn.com: golf/pga/scoreboard?dates=2026, tennis/atp/rankings,",
      "mma/ufc/scoreboard?dates=20261212, racing/nascar-premier/standings?season=2026"
    ),
    package = "jsonlite"
  )
}

fx_new_team_sports <- function() {
  # new-team-sports-viz, chunk load-espn: ESPN's public JSON for the NLL, AFL and women's volleyball
  season <- 2026
  espn <- function(path) {
    jsonlite::fromJSON(paste0("https://site.api.espn.com/apis/", path), simplifyVector = FALSE)
  }
  # one row per team, with the standings columns asked for
  standings <- function(path, columns) {
    page <- espn(paste0("v2/sports/", path, "/standings?season=", season))
    groups <- if (length(page$children)) page$children else list(page)
    lapply(groups, \(group) {
      lapply(group$standings$entries, \(entry) {
        stat <- \(name) Find(\(s) identical(s$name, name), entry$stats)$value
        bind_cols(
          tibble(team_id = entry$team$id, team = entry$team$displayName),
          as_tibble(sapply(columns, stat, simplify = FALSE))
        )
      }) |> bind_rows()
    }) |> bind_rows()
  }
  nll <- standings("lacrosse/nll", c("wins", "losses", "winPercent", "pointsFor", "pointsAgainst", "pointDifferential"))
  ladder <- standings("australian-football/afl", c("rank", "percentage"))
  volleyball <- standings(
    "volleyball/womens-college-volleyball",
    c("wins", "losses", "homeWins", "roadWins", "neutralWins")
  )
  afl_games <- espn(paste0("site/v2/sports/australian-football/afl/scoreboard?limit=1000&dates=", season))$events |>
    Filter(f = \(event) grepl("reg", event$season$slug) && event$status$type$completed) |>
    lapply(\(event) {
      game <- event$competitions[[1]]
      side <- \(where) Find(\(team) team$homeAway == where, game$competitors)$team$displayName
      tibble(ground = game$venue$fullName, home = side("home"), away = side("away"))
    }) |>
    bind_rows()
  stopifnot(nrow(nll) == 14, nrow(ladder) == 18, nrow(volleyball) > 300, nrow(afl_games) > 200)
  list(
    season = season, nll = nll, ladder = ladder, volleyball = volleyball, afl_games = afl_games,
    call = paste(
      "site.api.espn.com: lacrosse/nll, australian-football/afl and volleyball/womens-college-volleyball",
      "standings?season=2026, australian-football/afl/scoreboard?dates=2026"
    ),
    package = "jsonlite"
  )
}

fx_formula_1 <- function() {
  # formula-1-viz, chunk load-results: every Grand Prix since 2014 from Jolpica, 100 rows a request
  season <- 2026
  page <- function(year, offset) {
    url <- sprintf("https://api.jolpi.ca/ergast/f1/%d/results.json?limit=100&offset=%d", year, offset)
    for (wait in c(5, 15, 45, 90, NA)) { # the free server says "too many requests" when it is busy
      Sys.sleep(0.5)
      answer <- tryCatch(jsonlite::fromJSON(url, simplifyVector = FALSE)$MRData, error = identity)
      if (!inherits(answer, "error")) {
        return(answer)
      }
      if (is.na(wait)) stop(answer)
      Sys.sleep(wait)
    }
  }
  season_results <- function(year) {
    first <- page(year, 0)
    starts <- seq(0, as.integer(first$total) - 1, by = 100)[-1]
    pages <- c(list(first), lapply(starts, \(offset) page(year, offset)))
    lapply(pages, \(answer) lapply(answer$RaceTable$Races, \(race) {
      lapply(race$Results, \(row) {
        tibble(
          season = as.integer(race$season), round = as.integer(race$round), circuit = race$Circuit$circuitId,
          team_id = row$Constructor$constructorId, driver = paste(row$Driver$givenName, row$Driver$familyName),
          grid = as.integer(row$grid), position = as.integer(row$position), position_text = row$positionText,
          status = row$status, laps = as.integer(row$laps), points = as.numeric(row$points)
        )
      }) |> bind_rows()
    }) |> bind_rows()) |> bind_rows()
  }
  results <- lapply(2014:season, season_results) |> bind_rows()
  stopifnot(nrow(distinct(results, season, round)) == 275, nrow(results) == 5611)
  list(
    season = season, results = results,
    call = "api.jolpi.ca: ergast/f1/{2014 to 2026}/results.json", package = "jsonlite"
  )
}

fx_cfl <- function() {
  # cfl-viz, chunk load-games: ESPN's scoreboards for the CFL (it has 2021 and 2022) and the NFL
  scoreboard <- function(league, year) {
    page <- jsonlite::fromJSON(
      paste0("https://site.api.espn.com/apis/site/v2/sports/football/", league, "/scoreboard?limit=1000&dates=", year),
      simplifyVector = FALSE
    )
    lapply(Filter(\(event) event$status$type$completed, page$events), \(event) {
      teams <- event$competitions[[1]]$competitors
      host <- Find(\(team) team$homeAway == "home", teams)
      guest <- Find(\(team) team$homeAway == "away", teams)
      # the score after three quarters; NA when ESPN has no quarters for the game
      three <- \(team) if (length(team$linescores) >= 4) sum(sapply(team$linescores[1:3], \(q) q$value)) else NA
      tibble(
        season = event$season$year, stage = event$season$slug,
        home_id = host$team$id, home = host$team$displayName, home_score = as.integer(host$score), home_three = three(host),
        away_id = guest$team$id, away = guest$team$displayName, away_score = as.integer(guest$score), away_three = three(guest)
      )
    }) |> bind_rows()
  }
  cfl <- bind_rows(scoreboard("cfl", 2021), scoreboard("cfl", 2022))
  # ESPN files games by calendar year, so the 2025 season's January games come with 2026
  nfl <- lapply(2015:2026, \(year) scoreboard("nfl", year)) |>
    bind_rows() |>
    filter(stage == "regular-season", season %in% 2015:2025) |>
    select(season, home_score, away_score, home_three, away_three)
  stopifnot(nrow(cfl) == 154, nrow(nfl) == 2895)
  list(
    season = "2021, 2022", cfl = cfl, nfl = nfl,
    call = "site.api.espn.com: football/cfl/scoreboard?dates=2021 and 2022, football/nfl/scoreboard?dates=2015 to 2026",
    package = "jsonlite"
  )
}

fx_junior_hockey <- function() {
  # junior-hockey-viz, chunk load-games: the CHL's three leagues from HockeyTech
  season <- 2026
  schedules <- list(
    ohl = fastRhockey::ohl_schedule(season = season),
    whl = fastRhockey::whl_schedule(season = season),
    qmjhl = fastRhockey::qmjhl_schedule(season = season)
  )
  games <- bind_rows(lapply(schedules, as_tibble), .id = "league") |>
    filter(startsWith(game_status, "Final")) |>
    transmute(
      league, game_id,
      date = as.Date(substr(game_date, 1, 10)),
      home_id = as.character(home_team_id), home = home_team, home_goals = as.integer(home_score),
      away_id = as.character(away_team_id), away = away_team, away_goals = as.integer(away_score)
    )
  stopifnot(nrow(games) > 1900, !anyNA(games))
  list(
    season = season, games = games,
    call = "ohl_schedule(), whl_schedule(), qmjhl_schedule(season = 2026)", package = "fastRhockey"
  )
}

# ESPN's standings for one competition, one row per team, with the columns asked for
espn_standings <- function(path, columns, season) {
  page <- jsonlite::fromJSON(
    paste0("https://site.api.espn.com/apis/v2/sports/", path, "/standings?season=", season),
    simplifyVector = FALSE
  )
  groups <- if (length(page$children)) page$children else list(page)
  bind_rows(lapply(groups, \(group) {
    bind_rows(lapply(group$standings$entries, \(entry) {
      stat <- \(name) Find(\(s) identical(s$name, name), entry$stats)$value %||% NA_real_
      bind_cols(
        tibble(group = group$name %||% NA_character_, team_id = entry$team$id, team = entry$team$displayName),
        as_tibble(sapply(columns, stat, simplify = FALSE))
      )
    }))
  }))
}

fx_minor_hockey <- function() {
  # minor-hockey-viz, chunk load-hockeytech: the PWHL's 2025-26 table and 15 AHL seasons (2020 stopped
  # in March and 2021 was short, so both are left out)
  clean <- \(team) sub("^[a-z]+ - ", "", team) # "x - " marks a clinched place
  pwhl <- fastRhockey::pwhl_standings(season = 2026) |>
    transmute(team = clean(team), across(c(games = games_played, points, goals_for, goals_against), as.integer))
  ahl <- bind_rows(lapply(c(2010:2019, 2022:2026), \(season) {
    fastRhockey::ahl_standings(season = season) |>
      transmute(
        season = season, team = clean(team), games = as.integer(games_played), points = as.integer(points),
        goals_for = as.integer(goals_for), goals_against = as.integer(goals_against)
      )
  }))
  stopifnot(nrow(pwhl) == 8, all(pwhl$games == 30), n_distinct(ahl$season) == 15, all(count(ahl, season)$n >= 29))
  list(
    season = 2026, pwhl = pwhl, ahl = ahl,
    call = "fastRhockey::pwhl_standings(season = 2026), ahl_standings(season = 2010 to 2019 and 2022 to 2026)",
    package = "fastRhockey"
  )
}

fx_college_hockey <- function() {
  # minor-hockey-viz, chunk load-college: ESPN's 2026-27 college hockey records so far. The men's
  # `ties` column is empty, so the record comes from the "wins-losses-ties" text both have.
  standings <- function(path) {
    page <- jsonlite::fromJSON(
      paste0("https://site.api.espn.com/apis/v2/sports/hockey/", path, "/standings"),
      simplifyVector = FALSE
    )
    groups <- if (length(page$children)) page$children else list(page)
    entries <- do.call(c, lapply(groups, \(group) group$standings$entries))
    bind_rows(lapply(entries, \(entry) {
      overall <- Find(\(s) identical(s$name, "overall"), entry$stats)$displayValue
      record <- as.integer(strsplit(overall, "-")[[1]])
      tibble(
        team_id = entry$team$id, team = entry$team$displayName,
        wins = record[1], losses = record[2], ties = coalesce(record[3], 0L)
      )
    }))
  }
  college <- bind_rows(
    ncaa_mhockey = standings("mens-college-hockey"),
    ncaa_whockey = standings("womens-college-hockey"),
    .id = "league"
  )
  stopifnot(count(college, league)$n > 40, !anyNA(college), summarise(college, t = sum(ties), .by = league)$t > 0)
  list(
    season = 2027, college = college,
    call = "site.api.espn.com: hockey/mens-college-hockey and hockey/womens-college-hockey standings",
    package = "jsonlite"
  )
}

fx_spring_minor <- function() {
  # spring-minor-leagues-viz, chunk load-standings: ESPN's final tables and MLB's for Triple-A
  columns <- c("wins", "losses", "pointsFor", "pointsAgainst")
  spring <- bind_rows(
    espn_standings("football/xfl", columns, 2023) |> mutate(league = "xfl", season = 2023),
    lapply(2024:2026, \(year) espn_standings("football/ufl", columns, year) |> mutate(league = "ufl", season = year))
  )
  gleague <- espn_standings("basketball/nba-development", columns, 2026)
  diamond <- bind_rows(
    ncaa_baseball = espn_standings("baseball/college-baseball", columns, 2026),
    ncaa_softball = espn_standings("baseball/college-softball", columns, 2026),
    .id = "league"
  ) |>
    distinct(league, team_id, .keep_all = TRUE)
  mlb <- jsonlite::fromJSON(
    "https://statsapi.mlb.com/api/v1/standings?leagueId=112,117&season=2026",
    simplifyVector = FALSE
  )
  triple_a <- bind_rows(lapply(mlb$records, \(record) {
    bind_rows(lapply(record$teamRecords, \(x) {
      tibble(
        league_id = record$league$id, team_id = as.character(x$team$id), team = x$team$name,
        wins = x$wins, losses = x$losses, runs = x$runsScored, runs_allowed = x$runsAllowed
      )
    }))
  }))
  stopifnot(
    nrow(filter(spring, league == "ufl")) == 24, nrow(filter(spring, league == "xfl")) == 7, # ESPN leaves out the Arlington Renegades
    all(spring$wins + spring$losses == 10),
    nrow(gleague) == 31, nrow(triple_a) == 30, count(diamond, league)$n > 100
  )
  list(
    season = 2026, spring = spring, gleague = gleague, triple_a = triple_a, diamond = diamond,
    call = paste(
      "site.api.espn.com standings: football/xfl, football/ufl, basketball/nba-development,",
      "baseball/college-baseball, baseball/college-softball; statsapi.mlb.com standings, leagues 112 and 117"
    ),
    package = "jsonlite"
  )
}

fx_cricket <- function() {
  # cricket-national-teams-viz, chunk load-espn: the 2026 men's T20 World Cup and three T20 leagues,
  # and the Olympic basketball (2024) and men's hockey (2026) tournaments
  world_cup <- espn_standings("cricket/8604", c("rank", "matchesPlayed", "matchesWon", "netrr"), 2026)
  t20 <- c(t20_world_cup = 8604, caribbean = 8623, big_bash = 8044, bangladesh = 8653)
  matches <- bind_rows(lapply(names(t20), \(name) {
    page <- jsonlite::fromJSON(
      sprintf("https://site.api.espn.com/apis/site/v2/sports/cricket/%s/scoreboard?limit=500&dates=2026", t20[[name]]),
      simplifyVector = FALSE
    )
    bind_rows(lapply(page$events, \(event) {
      match <- event$competitions[[1]]
      # the side that batted first, from the first innings
      first <- Find(\(side) {
        innings <- Find(\(x) identical(as.integer(x$period), 1L), side$linescores)
        isTRUE(innings$isBatting)
      }, match$competitors)
      if (is.null(first)) return(NULL)
      second <- Find(\(side) side$id != first$id, match$competitors)
      innings <- Find(\(x) identical(as.integer(x$period), 1L), first$linescores)
      tibble(
        tournament = name, note = match$shortDescription %||% NA_character_, date = as.Date(event$date), first_id = first$id, second_id = second$id,
        runs = as.integer(innings$runs), wickets = as.integer(innings$wickets),
        overs = as.numeric(innings$overs), result = match$status$summary %||% NA_character_
      )
    }))
  }))
  basketball <- bind_rows(
    men = espn_standings("basketball/mens-olympics-basketball", c("wins", "losses", "pointsFor", "pointsAgainst"), 2024),
    women = espn_standings("basketball/womens-olympics-basketball", c("wins", "losses", "pointsFor", "pointsAgainst"), 2024),
    .id = "event"
  )
  olympics <- espn_standings("hockey/olympics-mens-ice-hockey", c("wins", "losses", "points"), 2026)
  stopifnot(count(basketball, event)$n == 12, nrow(olympics) == 12, nrow(matches) > 120)
  list(
    season = 2026, world_cup = world_cup, matches = matches, basketball = basketball, olympics = olympics,
    call = paste(
      "site.api.espn.com: cricket/8604 standings; cricket/8604, 8623, 8044 and 8653 scoreboards (2026);",
      "basketball/{mens,womens}-olympics-basketball standings (2024); hockey/olympics-mens-ice-hockey standings (2026)"
    ),
    package = "jsonlite"
  )
}

fixtures <- list(
  "cfb-viz/cfb_schedule" = fx_cfb_viz,
  "border_bars/mbb_team_box" = fx_border_bars_mbb,
  "border_bars/wnba_player_box" = fx_border_bars_wnba,
  "border_bars/nfl_schedule" = fx_border_bars_nfl,
  "mlb-viz/mlb_stats_api" = fx_mlb_viz,
  "mlb-viz/savant" = fx_mlb_viz_savant,
  "nhl-viz/nhl_api" = fx_nhl_viz,
  "reactable-integration/espn_fpi" = fx_reactable_fpi,
  "reactable-integration/nhl_skaters" = fx_reactable_nhl,
  "reactable-integration/nfl_schedule" = fx_reactable_nfl,
  "workflows/mlb_standings" = fx_workflows_mlb,
  "workflows/nhl_teams" = fx_workflows_nhl,
  "recipe-mlb-run-differential/mlb_schedule" = fx_recipe_mlb,
  "intl-basketball-viz/standings" = fx_intl_basketball,
  "intl-basketball-viz/more" = fx_intl_more,
  "intl-basketball-viz/wjbl" = fx_intl_women,
  "intl-basketball-viz/nbl" = fx_intl_espn,
  "euro-hockey-viz/standings" = fx_euro_hockey,
  "euro-hockey-viz/more" = fx_euro_hockey_more,
  "individual-sports-viz/espn" = fx_individual_sports,
  "new-team-sports-viz/espn" = fx_new_team_sports,
  "formula-1-viz/jolpica" = fx_formula_1,
  "cfl-viz/espn" = fx_cfl,
  "junior-hockey-viz/hockeytech" = fx_junior_hockey,
  "minor-hockey-viz/hockeytech" = fx_minor_hockey,
  "minor-hockey-viz/college" = fx_college_hockey,
  "spring-minor-leagues-viz/standings" = fx_spring_minor,
  "cricket-national-teams-viz/espn" = fx_cricket
)

fixture_dir <- file.path("vignettes", "fixtures")

save_fixture <- function(x, name) {
  # plain data frames: no package classes for readRDS() to need when the article reads it
  x <- lapply(x, function(v) if (is.data.frame(v)) as.data.frame(v) else v)
  x$taken <- Sys.Date()
  x$package <- paste(x$package, utils::packageVersion(x$package))
  path <- file.path(fixture_dir, paste0(name, ".rds"))
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  # write beside the target, check the size, and only then move it into place
  tmp <- tempfile(tmpdir = dirname(path), fileext = ".rds")
  on.exit(unlink(tmp))
  saveRDS(x, tmp, compress = "xz")
  kb <- file.size(tmp) / 1024
  if (kb > 200) stop(path, " would be ", round(kb), " KB; the limit is 200 KB")
  file.rename(tmp, path)
  message(sprintf("%s  %.1f KB  %s", path, kb, x$package))
}

write_readme <- function() {
  files <- sort(list.files(fixture_dir, pattern = "\\.rds$", recursive = TRUE))
  kb <- file.size(file.path(fixture_dir, files)) / 1024
  rows <- vapply(seq_along(files), function(i) {
    x <- readRDS(file.path(fixture_dir, files[i]))
    # exact names: `$` partial-matches (x$season would pick up a `season_results` element)
    season <- x[["season_id"]] %||% x[["season"]] %||% x[["mlb_season"]] %||% x[["nhl_season"]] %||%
      x[["cfb_season"]] %||% "n/a"
    sprintf("| `%s` | `%s` | %s | %s | %s | %.1f |", files[i], x$call, season, format(x$taken), x$package, kb[i])
  }, character(1))
  writeLines(c(
    "# Article fixtures",
    "",
    "Snapshots of the calls the pkgdown articles cannot make when the site builds: APIs a CI",
    "runner cannot rely on and web scrapes. Each article shows the real",
    "call, then reads its file here. `data-raw/article_fixtures.R` writes every file and this",
    "table; refresh one with `Rscript data-raw/article_fixtures.R <article>/<name>`.",
    "Limits: 200 KB a file, 2 MB in all.",
    "",
    "| File | Call | Season | Taken | Package | KB |",
    "|---|---|---|---|---|---|",
    rows,
    "",
    sprintf("Total: %.1f KB.", sum(kb))
  ), file.path(fixture_dir, "README.md"))
  if (sum(kb) > 2048) stop("the fixtures total ", round(sum(kb)), " KB; the limit is 2 MB")
}

wanted <- commandArgs(trailingOnly = TRUE)
if (!length(wanted)) wanted <- names(fixtures)
unknown <- setdiff(wanted, names(fixtures))
if (length(unknown)) {
  stop("unknown fixture ", toString(unknown), "; known: ", toString(names(fixtures)))
}
for (name in wanted) save_fixture(fixtures[[name]](), name)
write_readme()
