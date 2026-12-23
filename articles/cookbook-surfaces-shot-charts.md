# Surfaces and shot charts

On this page

Thirteen recipes for playing surfaces and the charts drawn on them:
[`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
for every sport it supports, team colors and a center logo, NBA and WNBA
shot charts from the stats-API shot files (moved onto the court with
[`sdv_court_coords()`](https://sdvplotR.sportsdataverse.org/reference/sdv_court_coords.md)),
a vertical half court, a college shot chart from ESPN’s locations, a
hockey goal map, a baseball field, a football drive chart, Euroleague
shots on the FIBA court, then the other surfaces (lacrosse, tennis,
volleyball, curling and more football, baseball, hockey and soccer
leagues, with all 59 in one grid) and an NCAA softball field. The
surfaces are drawn by [sportyR](https://sportyR.sportsdataverse.org).
The data is one season each from the NFL (nflreadr), the NBA, WNBA and
college basketball (hoopR and wehoop), the NHL (fastRhockey) and MLB
(baseballr). The NBA and WNBA shots are the stats-API shot files the
SportsDataverse publishes as GitHub releases, so nothing here calls
stats.nba.com or stats.wnba.com.

``` r

library(sdvplotR)
library(ggplot2)
library(dplyr, warn.conflicts = FALSE)

# sportyR's surfaces have no plot margin, which clips a title; give it room
titled <- theme(plot.margin = margin(12, 10, 8, 10))
```

## 1. Every surface sdvplotR can draw

`sdv_surface(sport)` picks sportyR’s regulation surface for the league:
a football field for the NFL and college football (their hash marks
differ), a court for the NBA, the WNBA and college basketball, a rink
and a baseball field. Surfaces use sportyR’s coordinates: the origin at
the center, in feet (yards for football), and the baseball field’s
origin at home plate.

``` r

surfaces <- c(
  nfl = "NFL field", cfb = "College football field", nba = "NBA court",
  wnba = "WNBA court", mbb = "College basketball court (men's and women's)",
  nhl = "NHL rink", mlb = "MLB field"
)
for (lg in names(surfaces)) {
  p <- sdv_surface(lg) + labs(title = surfaces[[lg]]) + titled
  # the baseball field paints the whole plot background grass green
  if (lg == "mlb") p <- p + theme(plot.title = element_text(colour = "white"))
  print(p)
}
```

![Seven regulation playing surfaces drawn by sportyR: an NFL field, a
college football field, NBA, WNBA and college basketball courts, an NHL
rink and an MLB
infield.](cookbook-surfaces-shot-charts_files/figure-html/every-surface-1.png)![Seven
regulation playing surfaces drawn by sportyR: an NFL field, a college
football field, NBA, WNBA and college basketball courts, an NHL rink and
an MLB
infield.](cookbook-surfaces-shot-charts_files/figure-html/every-surface-2.png)![Seven
regulation playing surfaces drawn by sportyR: an NFL field, a college
football field, NBA, WNBA and college basketball courts, an NHL rink and
an MLB
infield.](cookbook-surfaces-shot-charts_files/figure-html/every-surface-3.png)![Seven
regulation playing surfaces drawn by sportyR: an NFL field, a college
football field, NBA, WNBA and college basketball courts, an NHL rink and
an MLB
infield.](cookbook-surfaces-shot-charts_files/figure-html/every-surface-4.png)![Seven
regulation playing surfaces drawn by sportyR: an NFL field, a college
football field, NBA, WNBA and college basketball courts, an NHL rink and
an MLB
infield.](cookbook-surfaces-shot-charts_files/figure-html/every-surface-5.png)![Seven
regulation playing surfaces drawn by sportyR: an NFL field, a college
football field, NBA, WNBA and college basketball courts, an NHL rink and
an MLB
infield.](cookbook-surfaces-shot-charts_files/figure-html/every-surface-6.png)![Seven
regulation playing surfaces drawn by sportyR: an NFL field, a college
football field, NBA, WNBA and college basketball courts, an NHL rink and
an MLB
infield.](cookbook-surfaces-shot-charts_files/figure-html/every-surface-7.png)

`"wbb"` draws the same college court as `"mbb"`. sportyR’s theme leaves
no margin around the surface, so each plot here adds one (`titled`, from
the setup chunk) to keep its title from being clipped.

## 2. The champion’s field, with a logo at midfield

Given a `team`, the surface takes its colors (end zones, the paint and
apron, the center ice markings and boards); `center_logo = TRUE` adds
its logo at the center. The Super Bowl winner, read from nflverse’s
schedule:

``` r

super_bowl <- nflreadr::load_schedules(2025) |>
  as.data.frame() |>
  filter(game_type == "SB")
champion <- with(super_bowl, if_else(home_score > away_score, home_team, away_team))
super_bowl[, c("away_team", "away_score", "home_team", "home_score")]
#>   away_team away_score home_team home_score
#> 1       SEA         29        NE         13

sdv_surface("nfl", champion, center_logo = TRUE) +
  labs(title = paste0("Super Bowl champions: ", champion), caption = "Data: nflreadr::load_schedules()") +
  titled
```

![An NFL field with both end zones in the Seattle Seahawks' navy and the
Seahawks logo at midfield, for the winner of the Super Bowl after the
2025
season.](cookbook-surfaces-shot-charts_files/figure-html/champion-field-1.png)

These are stylized surfaces from the team’s two colors, not the
stadium’s real paint; `color_updates =` (passed to sportyR) overrides
any feature.

## 3. Every basketball court, in its league’s top team

NBA, WNBA and college courts differ in their lines (the three-point arc,
the lane width), and sportyR draws each league’s own. Each court here
belongs to its league’s best team: the most regular-season wins for the
pros, the best adjusted efficiency margin in men’s college basketball,
and the best average scoring margin in the women’s game. The pros’
regular seasons leave out the All-Star and cup-final games, which ESPN
also files as regular season.

``` r

most_wins <- function(schedule, box) {
  standard <- schedule |>
    as.data.frame() |>
    filter(season_type == 2, type_abbreviation == "STD") |>
    pull(game_id)
  box |>
    as.data.frame() |>
    filter(game_id %in% standard) |>
    summarise(wins = sum(team_winner), .by = team_abbreviation) |>
    arrange(desc(wins), team_abbreviation) |>
    slice_head(n = 1)
}
nba_best <- most_wins(hoopR::load_nba_schedule(2026), hoopR::load_nba_team_box(2026))
wnba_best <- most_wins(wehoop::load_wnba_schedule(2026), wehoop::load_wnba_team_box(2026))

mbb_ref <- sdv_teams("mbb")
mbb_best <- hoopR::load_mbb_ratings(2026) |>
  as.data.frame() |>
  mutate(team = mbb_ref$abbr[match(team_id, mbb_ref$team_id)]) |>
  filter(!is.na(team)) |>
  slice_max(adj_em, n = 1, with_ties = FALSE)

wbb_d1 <- wehoop::load_wbb_standings(2026) |>
  as.data.frame() |>
  distinct(team_id)
wbb_best <- wehoop::load_wbb_team_box(2026) |>
  as.data.frame() |>
  filter(season_type == 2, team_id %in% wbb_d1$team_id) |>
  summarise(margin = mean(team_score - opponent_team_score), .by = team_abbreviation) |>
  slice_max(margin, n = 1, with_ties = FALSE)

best <- c(
  nba = nba_best$team_abbreviation, wnba = wnba_best$team_abbreviation,
  mbb = mbb_best$team, wbb = wbb_best$team_abbreviation
)
best
#>    nba   wnba    mbb    wbb 
#>  "OKC"  "MIN" "MICH" "CONN"

for (lg in names(best)) {
  print(
    sdv_surface(lg, best[[lg]], center_logo = TRUE) +
      labs(title = paste(toupper(lg), best[[lg]])) +
      titled
  )
}
```

![Four basketball courts in the colors of each league's best 2025-26 or
2026 team, each with the team's logo at center court: the NBA, the WNBA,
men's college basketball and women's college
basketball.](cookbook-surfaces-shot-charts_files/figure-html/top-courts-1.png)![Four
basketball courts in the colors of each league's best 2025-26 or 2026
team, each with the team's logo at center court: the NBA, the WNBA,
men's college basketball and women's college
basketball.](cookbook-surfaces-shot-charts_files/figure-html/top-courts-2.png)![Four
basketball courts in the colors of each league's best 2025-26 or 2026
team, each with the team's logo at center court: the NBA, the WNBA,
men's college basketball and women's college
basketball.](cookbook-surfaces-shot-charts_files/figure-html/top-courts-3.png)![Four
basketball courts in the colors of each league's best 2025-26 or 2026
team, each with the team's logo at center court: the NBA, the WNBA,
men's college basketball and women's college
basketball.](cookbook-surfaces-shot-charts_files/figure-html/top-courts-4.png)

## 4. An NBA shot chart from the stats-API frame

hoopR’s `load_nba_stats_shots()` reads the stats-API shot file the
SportsDataverse publishes on GitHub: `x_legacy` / `y_legacy` in tenths
of a foot with the hoop at the origin. sportyR’s court has its origin at
center court, in feet.
[`sdv_court_coords()`](https://sdvplotR.sportsdataverse.org/reference/sdv_court_coords.md)
converts one to the other and adds `court_x` / `court_y`; every shot
lands on the left half, so draw that half with
`display_range = "defense"`. This loader names a season by the year it
starts (`2025` is 2025-26), and a game id starting `002` is the regular
season. The season’s top scorer from the floor:

``` r

nba_shots <- hoopR::load_nba_stats_shots(2025) |>
  as.data.frame() |>
  filter(substr(game_id, 1, 3) == "002")
stopifnot(all(nba_shots$season == 2026)) # the file's own season column is the ending year

leader <- nba_shots |>
  summarise(
    points = sum(shot_value[shot_result == "Made"]),
    team = names(which.max(table(team_tricode))),
    .by = c(person_id, player_name)
  ) |>
  slice_max(points, n = 1, with_ties = FALSE)
leader
#>   person_id player_name points team
#> 1   1629029      Dončić   1640  LAL

shots <- nba_shots |>
  filter(person_id == leader$person_id) |>
  sdv_court_coords()
head(shots[, c("x_legacy", "y_legacy", "court_x", "court_y")], 3)
#>   x_legacy y_legacy court_x court_y
#> 1      -60      125  -29.25    -6.0
#> 2       18      259  -15.85     1.8
#> 3      -88      248  -16.95    -8.8

team <- sdv_resolve(leader$team, league = "nba")
sdv_surface("nba", team, display_range = "defense") +
  geom_point(aes(court_x, court_y, fill = shot_result), data = shots,
    shape = 21, colour = "grey15", stroke = 0.25, size = 1.6, alpha = 0.8
  ) +
  scale_fill_manual(
    values = c(Made = unname(sdv_team_colors("nba", team)), Missed = "white"),
    name = NULL
  ) +
  labs(
    title = paste0(leader$player_name, ", 2025-26 regular season"),
    subtitle = sprintf("%s field goal attempts", format(nrow(shots), big.mark = ",")),
    caption = "Data: hoopR::load_nba_stats_shots()"
  ) +
  titled +
  theme(legend.position = "bottom")
```

![Half-court shot chart of the 2025-26 NBA regular season's leading
scorer from the field, every field goal attempt as a dot on his team's
court: made shots filled in the team's primary color, misses in white,
each with a dark
outline.](cookbook-surfaces-shot-charts_files/figure-html/nba-shots-1.png)

The paint is in the team’s primary color too, so a made shot drawn in
that color would vanish there: an outline (`shape = 21`) keeps every dot
visible. The stats API’s own tricodes (`OKC`, `GSW`, `SAS`) go through
[`sdv_resolve()`](https://sdvplotR.sportsdataverse.org/reference/sdv_resolve.md)
to sdvplotR’s keys. hoopR’s `nba_shotchartdetail()` uses the same frame
in `LOC_X` / `LOC_Y`: pass those names to
[`sdv_court_coords()`](https://sdvplotR.sportsdataverse.org/reference/sdv_court_coords.md).

## 5. The same for the WNBA

stats.wnba.com uses the same frame, so
[`sdv_court_coords()`](https://sdvplotR.sportsdataverse.org/reference/sdv_court_coords.md)
works unchanged, and `sdv_surface("wnba")` draws the WNBA’s court, whose
three-point arc is closer to the basket than the NBA’s. wehoop’s loader
takes the season’s own year, and a game id starting `1022` is the
regular season:

``` r

wnba_shots <- wehoop::load_wnba_stats_shots(2026) |>
  as.data.frame() |>
  filter(substr(game_id, 1, 4) == "1022")

wnba_leader <- wnba_shots |>
  summarise(
    points = sum(shot_value[shot_result == "Made"]),
    team = names(which.max(table(team_tricode))),
    .by = c(person_id, player_name)
  ) |>
  slice_max(points, n = 1, with_ties = FALSE)
wnba_leader
#>   person_id player_name points team
#> 1   1628909    Mitchell    897  IND

wnba_team <- sdv_resolve(wnba_leader$team, league = "wnba")
wnba_player <- wnba_shots |>
  filter(person_id == wnba_leader$person_id) |>
  sdv_court_coords()

sdv_surface("wnba", wnba_team, display_range = "defense") +
  geom_point(aes(court_x, court_y, fill = shot_result), data = wnba_player,
    shape = 21, colour = "grey15", stroke = 0.25, size = 1.7, alpha = 0.8
  ) +
  scale_fill_manual(
    values = c(Made = unname(sdv_team_colors("wnba", wnba_team)), Missed = "white"),
    name = NULL
  ) +
  labs(
    title = paste0(wnba_leader$player_name, ", 2026 regular season"),
    subtitle = sprintf("%s field goal attempts", format(nrow(wnba_player), big.mark = ",")),
    caption = "Data: wehoop::load_wnba_stats_shots()"
  ) +
  titled +
  theme(legend.position = "bottom")
```

![Half-court shot chart of the 2026 WNBA regular season's leading scorer
from the field, every field goal attempt on her team's court: made shots
filled in the team's primary color, misses in white, each with a dark
outline.](cookbook-surfaces-shot-charts_files/figure-html/wnba-shots-1.png)

## 6. A vertical half court: rotate the surface and the data

sportyR’s `rotation` turns the drawing; turn the points the same way. A
quarter turn counterclockwise (`rotation = 90`) maps each point `(x, y)`
to `(-y, x)` and puts the basket at the bottom, the way most shot charts
are drawn. `display_range` still names the half of the unrotated court.
The NBA’s second-leading scorer from the floor, with a two-dimensional
density of his attempts over the dots (both in neutral colors, which
read on the wood and on the team-colored paint):

``` r

second <- nba_shots |>
  summarise(
    points = sum(shot_value[shot_result == "Made"]),
    team = names(which.max(table(team_tricode))),
    .by = c(person_id, player_name)
  ) |>
  arrange(desc(points), person_id) |>
  slice(2)
second_team <- sdv_resolve(second$team, league = "nba")

turned <- nba_shots |>
  filter(person_id == second$person_id) |>
  sdv_court_coords() |>
  mutate(x = -court_y, y = court_x) # a quarter turn counterclockwise

sdv_surface("nba", second_team, display_range = "defense", rotation = 90) +
  geom_point(aes(x, y), data = turned, shape = 21, fill = "white", colour = "grey20",
    stroke = 0.2, alpha = 0.6, size = 1
  ) +
  geom_density_2d(aes(x, y), data = turned, colour = "black", linewidth = 0.4, bins = 8) +
  labs(
    title = paste0(second$player_name, ", 2025-26 regular season"),
    subtitle = "Every field goal attempt, with density contours",
    caption = "Data: hoopR::load_nba_stats_shots()"
  ) +
  titled
```

![Vertical half-court shot chart, basket at the bottom, of the 2025-26
NBA regular season's second-leading scorer from the field: every attempt
as a small white dot with black density contours over them, on a court
in his team's
colors.](cookbook-surfaces-shot-charts_files/figure-html/vertical-court-1.png)

`rotation = 270` (or `-90`) puts the basket at the top, with points
mapped to `(y, -x)`.

## 7. A college shot chart from ESPN’s locations

hoopR’s and wehoop’s ESPN shot files (`load_mbb_shots()`,
`load_wbb_shots()`) are in a different frame: `coordinate_x` /
`coordinate_y` are already feet from center court, with each team’s
shots at the basket it attacks. Don’t pass them to
[`sdv_court_coords()`](https://sdvplotR.sportsdataverse.org/reference/sdv_court_coords.md).
To put every shot at one basket, turn the ones at the right-hand basket
half a turn (flip both signs), then draw the left half. A few rows hold
placeholder values far off the court, so keep the ones on it. The
women’s game’s highest-volume shooter, 2025-26:

``` r

wbb_shots <- wehoop::load_wbb_shots(2026) |>
  as.data.frame() |>
  filter(
    !grepl("FreeThrow", type_text),
    abs(coordinate_x) <= 47, abs(coordinate_y) <= 25
  )

volume <- wbb_shots |>
  count(athlete_id_1, athlete_name_1, team_abbrev, name = "attempts") |>
  arrange(desc(attempts), athlete_id_1) |>
  slice_head(n = 1)
volume
#>   athlete_id_1 athlete_name_1 team_abbrev attempts
#> 1      5174674 Hannah Hidalgo          ND      714

college <- wbb_shots |>
  filter(athlete_id_1 == volume$athlete_id_1) |>
  mutate(
    flip = coordinate_x > 0,
    x = if_else(flip, -coordinate_x, coordinate_x),
    y = if_else(flip, -coordinate_y, coordinate_y),
    result = if_else(scoring_play, "Made", "Missed")
  )

sdv_surface("wbb", volume$team_abbrev, display_range = "defense") +
  geom_point(aes(x, y, fill = result), data = college,
    shape = 21, colour = "grey15", stroke = 0.25, size = 1.7, alpha = 0.8
  ) +
  scale_fill_manual(
    values = c(Made = unname(sdv_team_colors("wbb", volume$team_abbrev)), Missed = "white"),
    name = NULL
  ) +
  labs(
    title = paste0(volume$athlete_name_1, ", 2025-26"),
    subtitle = sprintf("%s field goal attempts, every game", format(nrow(college), big.mark = ",")),
    caption = "Data: wehoop::load_wbb_shots() (ESPN)"
  ) +
  titled +
  theme(legend.position = "bottom")
```

![Half-court shot chart, on a college court in her team's colors, of the
women's college basketball player with the most field goal attempts in
2025-26: made shots filled in the team's primary color, misses in white,
each with a dark
outline.](cookbook-surfaces-shot-charts_files/figure-html/college-shots-1.png)

The college court and the NBA’s share the 94-foot floor and the basket
5.25 ft from the baseline, so these feet need no scaling.

## 8. A hockey goal map on a team-colored rink

fastRhockey’s play-by-play `x` / `y` are feet on the NHL rink’s frame,
the one sportyR draws, with the origin at center ice. Teams switch ends
each period, so turn every goal at the left-hand net half a turn (flip
both signs) to put them all at the right-hand one, then draw the
attacking half with `display_range = "offense"`. The season file is
large (every event of every game), so keep only the goals and let the
rest go. The league’s top goal scorer, regular season, shootouts left
out:

``` r

goals <- fastRhockey::load_nhl_pbp(2026) |>
  as.data.frame() |>
  filter(event_type == "GOAL", season_type == "R", period_type != "SHOOTOUT") |>
  select(game_id, event_team_abbr, event_player_1_id, event_player_1_name, x, y, empty_net)
invisible(gc())

scorer <- goals |>
  count(event_player_1_id, event_player_1_name, event_team_abbr, name = "goals") |>
  arrange(desc(goals), event_player_1_id) |>
  slice_head(n = 1)
scorer
#>   event_player_1_id event_player_1_name event_team_abbr goals
#> 1           8477492    Nathan MacKinnon             COL    53

his <- goals |>
  filter(event_player_1_id == scorer$event_player_1_id, !is.na(x)) |>
  mutate(
    x_net = if_else(x < 0, -x, x),
    y_net = if_else(x < 0, -y, y),
    net = if_else(empty_net, "Empty net", "Goalie in net")
  )
nhl_team <- sdv_resolve(scorer$event_team_abbr, league = "nhl")

sdv_surface("nhl", nhl_team, display_range = "offense") +
  geom_point(aes(x_net, y_net, shape = net), data = his,
    size = 2.6, fill = sdv_team_colors("nhl", nhl_team, which = "secondary"), colour = "black", stroke = 0.4
  ) +
  scale_shape_manual(values = c(`Goalie in net` = 21, `Empty net` = 24), name = NULL) +
  labs(
    title = sprintf("%s's %d goals, 2025-26", scorer$event_player_1_name, scorer$goals),
    subtitle = "Regular season, from where each was shot",
    caption = "Data: fastRhockey::load_nhl_pbp()"
  ) +
  titled +
  theme(legend.position = "bottom")
```

![Offensive half of an NHL rink in the colors of the 2025-26 regular
season's top goal scorer's team, with each of his goals as a dot at the
spot it was shot
from.](cookbook-surfaces-shot-charts_files/figure-html/goal-map-1.png)

`x_fixed` / `y_fixed` in the same file already put the home team’s shots
on the right, but they mirror the away team’s (only `x` changes sign);
the half turn here keeps each shot on the side it was taken from.

## 9. A baseball field with a logo in center field

Baseball fields have no team-colored lines, so
`sdv_surface("mlb", team)` draws the regulation field. Its origin is
home plate, so `center_logo = TRUE` puts the logo in shallow center
field instead: midway between second base and the center-field fence
(263.6 ft out on an MLB field), 0.15 x the center-field distance across
(60 ft). The field also paints the whole plot background green, so set
titles in white. The team with MLB’s best 2026 record:

``` r

mlb_ids <- baseballr::mlb_teams(season = 2026, sport_ids = 1) |>
  as.data.frame() |>
  select(team_records_team_id = team_id, team_abbreviation, team_full_name)
mlb_best <- baseballr::mlb_standings(season = 2026, league_id = "103,104") |>
  as.data.frame() |>
  inner_join(mlb_ids, by = "team_records_team_id") |>
  slice_max(team_records_wins, n = 1, with_ties = FALSE) |>
  transmute(
    team = sdv_resolve(team_abbreviation, league = "mlb"),
    name = team_full_name, wins = team_records_wins, losses = team_records_losses
  )
mlb_best
#>   team              name wins losses
#> 1    8 Milwaukee Brewers  103     59

sdv_surface("mlb", mlb_best$team, center_logo = TRUE) +
  labs(
    title = sprintf("%s, %d-%d: MLB's best record in 2026", mlb_best$name, mlb_best$wins, mlb_best$losses),
    caption = "Data: baseballr::mlb_standings() (MLB Stats API)"
  ) +
  titled +
  theme(plot.title = element_text(colour = "white"), plot.caption = element_text(colour = "white"))
```

![A regulation MLB baseball field with the logo of the team with the
best 2026 regular-season record in center
field.](cookbook-surfaces-shot-charts_files/figure-html/baseball-field-1.png)

Any ggplot layer goes on a surface in the surface’s units: here feet
from home plate, so a spray chart’s hit locations drop straight in.

## 10. A football drive chart

A field is a canvas for drives: one arrow per possession, from where it
started to where it ended, the winner driving left to right and the
loser right to left. nflverse’s play-by-play gives each drive’s start
and end as `"SEA 25"` (a team’s own 25) or `"NE 30"` (the opponent’s
30); convert both to yards from the offense’s own goal line. A field’s
`x` runs from -50 (one goal line) to 50 (the other) in yards. Super Bowl
LX:

``` r

pbp <- nflreadr::load_pbp(2025) |>
  as.data.frame() |>
  filter(game_id == super_bowl$game_id, !is.na(posteam), !is.na(fixed_drive))

own_yards <- function(spot, team) {
  side <- sub(" .*", "", spot)
  yards <- as.numeric(sub(".* ", "", spot))
  if_else(side == team, yards, 100 - yards) # "MID 50" is 50 either way
}

drives <- pbp |>
  summarise(
    start = first(drive_start_yard_line),
    end = first(drive_end_yard_line),
    result = first(fixed_drive_result),
    .by = c(fixed_drive, posteam)
  ) |>
  mutate(
    from = own_yards(start, posteam),
    to = if_else(result == "Touchdown", 100, own_yards(end, posteam)),
    winner = posteam == champion,
    x = if_else(winner, from - 50, 50 - from),
    xend = if_else(winner, to - 50, 50 - to)
  ) |>
  filter(!is.na(from), !is.na(to)) |>
  arrange(fixed_drive) |>
  mutate(lane = row_number(), .by = winner)
gap <- 25 / max(drives$lane) # spread each team's drives over its half of the field's width
drives <- mutate(drives, y = if_else(winner, gap * lane, -gap * lane))
count(drives, posteam, result)
#>   posteam        result n
#> 1      NE   End of half 2
#> 2      NE Opp touchdown 1
#> 3      NE          Punt 8
#> 4      NE     Touchdown 2
#> 5      NE      Turnover 2
#> 6     SEA    Field goal 5
#> 7     SEA          Punt 7
#> 8     SEA     Touchdown 1

# both teams' primaries are navy, so the loser takes its secondary
loser <- setdiff(drives$posteam, champion)
drive_colors <- c(sdv_team_colors("nfl", champion), sdv_team_colors("nfl", loser, which = "secondary"))
drive_colors
#>       SEA        NE 
#> "#002244" "#c60c30"

sdv_surface("nfl") +
  geom_segment(aes(x = x, xend = xend, y = y, yend = y, colour = posteam), data = drives,
    linewidth = 1.6, arrow = arrow(length = unit(0.12, "cm"), type = "closed")
  ) +
  geom_text(aes(x = xend, y = y, label = result, hjust = if_else(winner, -0.1, 1.1)),
    data = drives, size = 2.2, colour = "white"
  ) +
  scale_colour_manual(values = drive_colors, guide = "none") +
  labs(
    title = sprintf("Super Bowl LX: %s %d, %s %d",
      super_bowl$away_team, super_bowl$away_score, super_bowl$home_team, super_bowl$home_score
    ),
    subtitle = sprintf("Every drive, in order from the middle out; %s's run left to right in the top half", champion),
    caption = "Data: nflreadr::load_pbp()"
  ) +
  titled
```

![An NFL field with one arrow per drive of Super Bowl LX: the Seattle
Seahawks' drives in the top half running left to right in navy and the
New England Patriots' in the bottom half running right to left in red,
each labelled with how it
ended.](cookbook-surfaces-shot-charts_files/figure-html/drive-chart-1.png)

`sdv_surface("nfl", team)` paints both end zones in one team’s color, so
a two-team chart reads better on the plain field.

## 11. Euroleague shots on the FIBA court

hoopR’s `euroleague_game_points()` reports each shot in centimeters from
the hoop, both teams on one basket and free throws as `-1,-1`.
`sdv_court_coords(provider = "euroleague")` moves them onto the FIBA
court `sdv_surface("fiba")` draws, in meters, and turns the free throws
into `NA`. A few hand-written shots stand in for a game here: the rim,
the free-throw line, the top of the arc, a corner three and a free
throw.

``` r

euro <- data.frame(coord_x = c(0, 0, 0, -650, -1), coord_y = c(0, 422.5, 675, 50, -1))
euro <- sdv_court_coords(euro, "coord_x", "coord_y", provider = "euroleague")
euro
#>   coord_x coord_y court_x court_y
#> 1       0     0.0 -12.425     0.0
#> 2       0   422.5  -8.200     0.0
#> 3       0   675.0  -5.675     0.0
#> 4    -650    50.0 -11.925    -6.5
#> 5      -1    -1.0      NA      NA

sdv_surface("fiba", display_range = "defense") +
  geom_point(aes(court_x, court_y), data = euro, colour = "red", size = 3, na.rm = TRUE) +
  labs(title = "Euroleague shot locations on the FIBA court", caption = "hoopR::euroleague_game_points() columns") +
  titled
```

![The left half of a FIBA court with four red dots: at the rim, on the
free-throw line, at the top of the three-point arc and in a
corner.](cookbook-surfaces-shot-charts_files/figure-html/euroleague-fiba-1.png)

## 12. Every other sport and league sportyR draws

[`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
takes 59 surface keys, the same table sdvplot-js uses: beyond the
leagues above, the CFL and NFHS fields, the NFHS court, Little League,
PONY and NFHS baseball, the IIHF, NWHL and the PWHL’s own rink, the EPL,
MLS, NWSL, FIFA and NCAA pitches, and four sports of their own:
lacrosse, tennis, volleyball and curling. Only the keys that are also
leagues of
[`sdv_leagues()`](https://sdvplotR.sportsdataverse.org/reference/sdv_leagues.md)
(the PWHL and, in lacrosse, the PLL, the NLL and the NCAA’s among these)
take a `team`; the others have no team identities yet and error if given
one.

``` r

more <- c(
  cfl = "CFL field", nfhs_football = "NFHS football field", nfhs_basketball = "NFHS basketball court",
  little_league = "Little League field", iihf = "IIHF rink", pwhl = "PWHL rink"
)
for (lg in names(more)) {
  p <- sdv_surface(lg) + labs(title = more[[lg]]) + titled
  if (lg == "little_league") p <- p + theme(plot.title = element_text(colour = "white"))
  print(p)
}
```

![Six more regulation surfaces drawn by sportyR: a CFL field, an NFHS
football field, an NFHS basketball court, a Little League field, an IIHF
rink and the PWHL's
rink.](cookbook-surfaces-shot-charts_files/figure-html/more-leagues-1.png)![Six
more regulation surfaces drawn by sportyR: a CFL field, an NFHS football
field, an NFHS basketball court, a Little League field, an IIHF rink and
the PWHL's
rink.](cookbook-surfaces-shot-charts_files/figure-html/more-leagues-2.png)![Six
more regulation surfaces drawn by sportyR: a CFL field, an NFHS football
field, an NFHS basketball court, a Little League field, an IIHF rink and
the PWHL's
rink.](cookbook-surfaces-shot-charts_files/figure-html/more-leagues-3.png)![Six
more regulation surfaces drawn by sportyR: a CFL field, an NFHS football
field, an NFHS basketball court, a Little League field, an IIHF rink and
the PWHL's
rink.](cookbook-surfaces-shot-charts_files/figure-html/more-leagues-4.png)![Six
more regulation surfaces drawn by sportyR: a CFL field, an NFHS football
field, an NFHS basketball court, a Little League field, an IIHF rink and
the PWHL's
rink.](cookbook-surfaces-shot-charts_files/figure-html/more-leagues-5.png)![Six
more regulation surfaces drawn by sportyR: a CFL field, an NFHS football
field, an NFHS basketball court, a Little League field, an IIHF rink and
the PWHL's
rink.](cookbook-surfaces-shot-charts_files/figure-html/more-leagues-6.png)

Lacrosse has seven leagues: the NLL’s box, the PLL, World Lacrosse, and
the NCAA and USA Lacrosse men’s and women’s fields. Tennis (ATP, WTA,
ITF, ITA, USTA, NCAA), volleyball (FIVB, USA Volleyball, NCAA) and
curling (WCF, Curling Canada) follow.

``` r

sports <- c(
  nll = "NLL box lacrosse", ncaa_wlacrosse = "NCAA women's lacrosse", pll = "PLL lacrosse",
  atp = "ATP tennis court", fivb = "FIVB volleyball court", wcf = "WCF curling sheet"
)
for (lg in names(sports)) {
  # a curling sheet is long and thin: turn it to fill a wide plot
  p <- if (lg == "wcf") sdv_surface(lg, rotation = 90) else sdv_surface(lg)
  print(p + labs(title = sports[[lg]]) + titled)
}
```

![Six more surfaces drawn by sportyR: an NLL box lacrosse floor, an NCAA
women's lacrosse field, a PLL field, an ATP tennis court, an FIVB
volleyball court and a WCF curling
sheet.](cookbook-surfaces-shot-charts_files/figure-html/new-sports-1.png)![Six
more surfaces drawn by sportyR: an NLL box lacrosse floor, an NCAA
women's lacrosse field, a PLL field, an ATP tennis court, an FIVB
volleyball court and a WCF curling
sheet.](cookbook-surfaces-shot-charts_files/figure-html/new-sports-2.png)![Six
more surfaces drawn by sportyR: an NLL box lacrosse floor, an NCAA
women's lacrosse field, a PLL field, an ATP tennis court, an FIVB
volleyball court and a WCF curling
sheet.](cookbook-surfaces-shot-charts_files/figure-html/new-sports-3.png)![Six
more surfaces drawn by sportyR: an NLL box lacrosse floor, an NCAA
women's lacrosse field, a PLL field, an ATP tennis court, an FIVB
volleyball court and a WCF curling
sheet.](cookbook-surfaces-shot-charts_files/figure-html/new-sports-4.png)![Six
more surfaces drawn by sportyR: an NLL box lacrosse floor, an NCAA
women's lacrosse field, a PLL field, an ATP tennis court, an FIVB
volleyball court and a WCF curling
sheet.](cookbook-surfaces-shot-charts_files/figure-html/new-sports-5.png)![Six
more surfaces drawn by sportyR: an NLL box lacrosse floor, an NCAA
women's lacrosse field, a PLL field, an ATP tennis court, an FIVB
volleyball court and a WCF curling
sheet.](cookbook-surfaces-shot-charts_files/figure-html/new-sports-6.png)

All 59 keys, in the order of the table in
[`?sdv_surface`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md).
Keys that share a ‘sportyR’ surface (the AAF, UFL, USFL and XFL use the
NFL field; the WHL the NHL rink) draw the same picture. No team is
given, so this needs no network.

``` r

keys <- c(
  "nfl", "aaf", "ufl", "usfl", "xfl", "cfb", "cfl", "nfhs_football",
  "nba", "nbagl", "wnba", "mbb", "wbb", "fiba", "nfhs_basketball",
  "mlb", "milb", "pony", "ncaa_baseball", "little_league", "nfhs_baseball", "ncaa_softball",
  "nhl", "whl", "pwhl", "ahl", "echl", "ohl", "qmjhl", "ushl", "phf", "iihf", "nwhl",
  "ncaa_mhockey", "ncaa_whockey",
  "soccer", "fifa", "epl", "mls", "nwsl", "ncaa_soccer",
  "nll", "pll", "world_lacrosse", "ncaa_mlacrosse", "ncaa_wlacrosse", "usa_mlacrosse", "usa_wlacrosse",
  "atp", "wta", "itf", "ita", "usta", "ncaa_tennis",
  "fivb", "usa_volleyball", "ncaa_volleyball",
  "wcf", "curling_canada"
)
```

``` r

# the diamonds sit on dark grass, so their titles are white
diamonds <- c("mlb", "milb", "pony", "ncaa_baseball", "little_league", "nfhs_baseball", "ncaa_softball")
for (lg in keys) {
  p <- if (lg %in% c("wcf", "curling_canada")) sdv_surface(lg, rotation = 90) else sdv_surface(lg)
  title_colour <- if (lg %in% diamonds) "white" else "black"
  print(p + labs(title = lg) + theme(plot.title = element_text(size = 18, face = "bold", colour = title_colour)))
}
```

![The plain regulation surface sportyR draws for the "nfl" key, titled
with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-1.png)![The
plain regulation surface sportyR draws for the "aaf" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-2.png)![The
plain regulation surface sportyR draws for the "ufl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-3.png)![The
plain regulation surface sportyR draws for the "usfl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-4.png)![The
plain regulation surface sportyR draws for the "xfl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-5.png)![The
plain regulation surface sportyR draws for the "cfb" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-6.png)![The
plain regulation surface sportyR draws for the "cfl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-7.png)![The
plain regulation surface sportyR draws for the "nfhs_football" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-8.png)![The
plain regulation surface sportyR draws for the "nba" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-9.png)![The
plain regulation surface sportyR draws for the "nbagl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-10.png)![The
plain regulation surface sportyR draws for the "wnba" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-11.png)![The
plain regulation surface sportyR draws for the "mbb" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-12.png)![The
plain regulation surface sportyR draws for the "wbb" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-13.png)![The
plain regulation surface sportyR draws for the "fiba" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-14.png)![The
plain regulation surface sportyR draws for the "nfhs_basketball" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-15.png)![The
plain regulation surface sportyR draws for the "mlb" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-16.png)![The
plain regulation surface sportyR draws for the "milb" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-17.png)![The
plain regulation surface sportyR draws for the "pony" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-18.png)![The
plain regulation surface sportyR draws for the "ncaa_baseball" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-19.png)![The
plain regulation surface sportyR draws for the "little_league" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-20.png)![The
plain regulation surface sportyR draws for the "nfhs_baseball" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-21.png)![The
plain regulation surface sportyR draws for the "ncaa_softball" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-22.png)![The
plain regulation surface sportyR draws for the "nhl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-23.png)![The
plain regulation surface sportyR draws for the "whl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-24.png)![The
plain regulation surface sportyR draws for the "pwhl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-25.png)![The
plain regulation surface sportyR draws for the "ahl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-26.png)![The
plain regulation surface sportyR draws for the "echl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-27.png)![The
plain regulation surface sportyR draws for the "ohl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-28.png)![The
plain regulation surface sportyR draws for the "qmjhl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-29.png)![The
plain regulation surface sportyR draws for the "ushl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-30.png)![The
plain regulation surface sportyR draws for the "phf" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-31.png)![The
plain regulation surface sportyR draws for the "iihf" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-32.png)![The
plain regulation surface sportyR draws for the "nwhl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-33.png)![The
plain regulation surface sportyR draws for the "ncaa_mhockey" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-34.png)![The
plain regulation surface sportyR draws for the "ncaa_whockey" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-35.png)![The
plain regulation surface sportyR draws for the "soccer" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-36.png)![The
plain regulation surface sportyR draws for the "fifa" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-37.png)![The
plain regulation surface sportyR draws for the "epl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-38.png)![The
plain regulation surface sportyR draws for the "mls" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-39.png)![The
plain regulation surface sportyR draws for the "nwsl" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-40.png)![The
plain regulation surface sportyR draws for the "ncaa_soccer" key, titled
with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-41.png)![The
plain regulation surface sportyR draws for the "nll" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-42.png)![The
plain regulation surface sportyR draws for the "pll" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-43.png)![The
plain regulation surface sportyR draws for the "world_lacrosse" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-44.png)![The
plain regulation surface sportyR draws for the "ncaa_mlacrosse" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-45.png)![The
plain regulation surface sportyR draws for the "ncaa_wlacrosse" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-46.png)![The
plain regulation surface sportyR draws for the "usa_mlacrosse" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-47.png)![The
plain regulation surface sportyR draws for the "usa_wlacrosse" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-48.png)![The
plain regulation surface sportyR draws for the "atp" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-49.png)![The
plain regulation surface sportyR draws for the "wta" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-50.png)![The
plain regulation surface sportyR draws for the "itf" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-51.png)![The
plain regulation surface sportyR draws for the "ita" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-52.png)![The
plain regulation surface sportyR draws for the "usta" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-53.png)![The
plain regulation surface sportyR draws for the "ncaa_tennis" key, titled
with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-54.png)![The
plain regulation surface sportyR draws for the "fivb" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-55.png)![The
plain regulation surface sportyR draws for the "usa_volleyball" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-56.png)![The
plain regulation surface sportyR draws for the "ncaa_volleyball" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-57.png)![The
plain regulation surface sportyR draws for the "wcf" key, titled with
the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-58.png)![The
plain regulation surface sportyR draws for the "curling_canada" key,
titled with the
key.](cookbook-surfaces-shot-charts_files/figure-html/all-surfaces-59.png)

## 13. A softball field for an NCAA team

`"ncaa_softball"` is both a team league and a surface. As on a baseball
field, no part of the infield takes a team colour, so the team is
checked and the field keeps sportyR’s look. `center_logo = TRUE` would
put the logo in shallow center field, as on a baseball field; here it
goes in the title instead, with
[`ggtitle_image()`](https://sdvplotR.sportsdataverse.org/reference/ggtitle_image.md).
Like baseball, the field’s origin is home plate.

``` r

sdv_surface("ncaa_softball", "UCLA") +
  ggtitle_image(title_image = "UCLA", title = "A regulation NCAA softball field, for UCLA", image_height = 25, league = "ncaa_softball") +
  theme_title_image(size = 14, face = "bold", colour = "white") +
  titled
```

![A regulation NCAA softball field drawn by sportyR, with the UCLA
Bruins logo beside the
title.](cookbook-surfaces-shot-charts_files/figure-html/softball-field-1.png)

## **Our Authors**

- [Saiem Gilani](https://x.com/saiemgilani)  
  [![@saiemgilani](https://img.shields.io/twitter/follow/saiemgilani?color=blue&label=%40saiemgilani&logo=x&style=for-the-badge)](https://x.com/saiemgilani)
  [![@saiemgilani](https://img.shields.io/github/followers/saiemgilani?color=eee&logo=Github&style=for-the-badge)](https://github.com/saiemgilani)
- [Sebastian Carl](https://x.com/mrcaseb)  
  [![@mrcaseb](https://img.shields.io/twitter/follow/mrcaseb?color=blue&label=%40mrcaseb&logo=x&style=for-the-badge)](https://x.com/mrcaseb)
  [![@mrcaseb](https://img.shields.io/github/followers/mrcaseb?color=eee&logo=Github&style=for-the-badge)](https://github.com/mrcaseb)
- [Jared Lee](https://github.com/Kazink36)  
  [![@Kazink36](https://img.shields.io/github/followers/Kazink36?color=eee&logo=Github&style=for-the-badge)](https://github.com/Kazink36)
- [Camden Kay](https://x.com/camdenkay)  
  [![@camdenkay](https://img.shields.io/twitter/follow/camdenkay?color=blue&label=%40camdenkay&logo=x&style=for-the-badge)](https://x.com/camdenkay)
  [![@camdenk](https://img.shields.io/github/followers/camdenk?color=eee&logo=Github&style=for-the-badge)](https://github.com/camdenk)
- [Andrew Weatherman](https://github.com/andreweatherman) (gtUtils)  
  [![@andreweatherman](https://img.shields.io/github/followers/andreweatherman?color=eee&logo=Github&style=for-the-badge)](https://github.com/andreweatherman)

## **Citation**

To cite the [**`sdvplotR`**](https://sdvplotR.sportsdataverse.org/) R
package in publications, use:

BibTeX Citation

``` bibtex
@misc{gilani_carl_lee_kay_weatherman_sdvplotR,
  author = {Gilani, Saiem and Carl, Sebastian and Lee, Jared and Kay, Camden and Weatherman, Andrew},
  title = {sdvplotR: The SportsDataverse's R Package for Multi-League Sports Plotting.},
  url = {https://sdvplotR.sportsdataverse.org},
  year = {2026}
}
```

## **Related SportsDataverse packages**

- [**sdvplot**](https://sdvplot.sportsdataverse.org/) - the Python
  plotting package
- [**sdvplot-js**](https://plot.sportsdataverse.org/) - the JavaScript /
  TypeScript plotting packages
- [**cfbfastR**](https://cfbfastR.sportsdataverse.org/) - college
  football
- [**hoopR**](https://hoopR.sportsdataverse.org/) - men’s basketball
- [**wehoop**](https://wehoop.sportsdataverse.org/) - women’s basketball
- [**baseballr**](https://baseballr.sportsdataverse.org/) - baseball
- [**fastRhockey**](https://fastRhockey.sportsdataverse.org/) - hockey
- [**oddsapiR**](https://oddsapiR.sportsdataverse.org/) - betting odds
- [**sportyR**](https://sportyR.sportsdataverse.org/) - playing surfaces
- [**sportsdataverse-py**](https://py.sportsdataverse.org/) - the Python
  package
- [**sportsdataverse-R**](https://r.sportsdataverse.org/) - the R
  meta-package
