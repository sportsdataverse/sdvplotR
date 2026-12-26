# European Hockey Visualizations

On this page

European hockey, from the SHL to the Metal Ligaen:

- the SHL’s final table, built from every regular-season game;
- the SHL’s points race;
- the SHL’s goals for against goals against;
- the Ligue Magnus table in team colors;
- goals for and against in seven more leagues;
- logos for the Czech and Swiss federations’ leagues;
- when a top-six place in the SHL is safe, checked against seven past
  seasons.

The data comes from
[fastRhockey](https://fastRhockey.sportsdataverse.org), which reads each
league’s own data service. The team codes and ids they return are the
ones sdvplotR’s team index keys these leagues by. [Leagues and
Identifiers](https://sdvplotR.sportsdataverse.org/articles/leagues-and-identifiers.md)
lists what each league’s `team_id` is.

``` r

library(sdvplotR)
library(ggplot2)
library(dplyr)
library(gt)
```

## Load the season

``` r

# every 2025-26 SHL regular-season game
shl_games <- fastRhockey::shl_schedule(season = 2026) |>
  filter(state == "post-game") |>
  transmute(
    date = as.Date(start_date_time),
    home = home_team_names_code, away = away_team_names_code,
    home_name = home_team_names_long, away_name = away_team_names_long,
    home_score = home_team_score, away_score = away_team_score, overtime, shootout
  )
# the final 2025-26 Ligue Magnus regular-season table (phase 560)
magnus <- fastRhockey::magnus_standings(phase_id = 560) |>
  select(rank, team_id, team, games_played, wins, ot_wins, ot_losses, losses, points, goals_for, goals_against)
```

These calls are read from a snapshot taken on November 26, 2026
(fastRhockey 1.1.0), because the leagues’ data services are not called
when this site is built. `data-raw/article_fixtures.R` takes it with the
same code.

The SHL codes in the schedule (`FHC`, `SKE`, `ÖRE`) are the index’s
`team_id`s, and so are the Ligue Magnus team ids.
[`sdv_resolve()`](https://sdvplotR.sportsdataverse.org/reference/sdv_resolve.md)
confirms that every one is in the index (`TRUE` for both leagues):

``` r

magnus <- mutate(magnus, team_id = as.character(team_id))
shl_teams <- sort(unique(c(shl_games$home, shl_games$away)))
c(
  shl = !anyNA(sdv_resolve(shl_teams, "shl", id_system = "team_id")),
  magnus = !anyNA(sdv_resolve(magnus$team_id, "magnus", id_system = "team_id"))
)
#>    shl magnus 
#>   TRUE   TRUE

caption_shl <- "Data: SHL via fastRhockey | Viz: sdvplotR"
caption_magnus <- "Data: FFHG via fastRhockey | Viz: sdvplotR"
```

## Build the SHL table from the games

The SHL gives three points for a win in regulation, two for a win in
overtime or a shootout, and one for a loss in overtime or a shootout.
One row per team per game, then a sum:

``` r

team_games <- bind_rows(
  transmute(shl_games, date, team = home, name = home_name, gf = home_score, ga = away_score, overtime, shootout),
  transmute(shl_games, date, team = away, name = away_name, gf = away_score, ga = home_score, overtime, shootout)
) |>
  mutate(
    extra = overtime | shootout,
    pts = case_when(gf > ga & !extra ~ 3, gf > ga ~ 2, extra ~ 1, TRUE ~ 0)
  )

shl <- team_games |>
  group_by(team, name) |>
  summarise(
    gp = n(), w = sum(gf > ga & !extra), otw = sum(gf > ga & extra),
    otl = sum(gf < ga & extra), l = sum(gf < ga & !extra),
    pts = sum(pts), gf = sum(gf), ga = sum(ga),
    .groups = "drop"
  ) |>
  mutate(diff = gf - ga) |>
  arrange(desc(pts), desc(diff)) |>
  mutate(rank = row_number())

stopifnot(nrow(shl) == 14, all(shl$gp == 52))
```

## 1. The SHL’s final table

A gt table with
[`gt_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_logos.md)
for the logos, and
[`gt_cutline()`](https://sdvplotR.sportsdataverse.org/reference/gt_cutline.md)
under sixth place (straight to the quarterfinals) and tenth place (the
last place in the eighth-finals).

``` r

shl |>
  mutate(logo = team) |>
  select(rank, logo, name, gp, w, otw, otl, l, pts, gf, ga, diff) |>
  gt() |>
  gt_sdv_logos(columns = "logo", league = "shl", height = 24) |>
  cols_align(align = "left", columns = name) |>
  cols_label(
    rank = "", logo = "", name = "Team", gp = "GP", w = "W", otw = "OTW", otl = "OTL",
    l = "L", pts = "PTS", gf = "GF", ga = "GA", diff = "DIFF"
  ) |>
  tab_header(
    title = "SHL standings, 2025-26",
    subtitle = "Final regular season, built from all 364 games"
  ) |>
  tab_source_note(caption_shl) |>
  gt_theme_athletic() |>
  gt_cutline(after = 6) |>
  gt_cutline(after = 10)
```

| SHL standings, 2025-26 |  |  |  |  |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|----|----|----|----|
| Final regular season, built from all 364 games |  |  |  |  |  |  |  |  |  |  |  |
|  |  | Team | GP | W | OTW | OTL | L | PTS | GF | GA | DIFF |
| 1 | ![Skellefteå AIK](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/27/274e98a4b6976f77d48b7b73d109896c68604a3ebea80b59d1c334354b6d3a6b.svg) | Skellefteå AIK | 52 | 30 | 6 | 6 | 10 | 108 | 182 | 121 | 61 |
| 2 | ![Frölunda HC](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d4/d40abc8d1a83756b9047f35e2e6b2c20ca3819ad975e997fadd3380e630f1108.svg) | Frölunda HC | 52 | 30 | 4 | 3 | 15 | 101 | 161 | 106 | 55 |
| 3 | ![Växjö Lakers](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/51/5189c79f07dc37374ed40d7a0b2eafb0c1b5bc5fba12f2b3ee044acc43d1d1a2.svg) | Växjö Lakers | 52 | 26 | 6 | 4 | 16 | 94 | 150 | 136 | 14 |
| 4 | ![Rögle BK](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/96/962c5b4d4caf77747ae04237bc9b076ece516833fe08c13af97a33bd55279f4a.svg) | Rögle BK | 52 | 25 | 5 | 8 | 14 | 93 | 155 | 123 | 32 |
| 5 | ![Färjestad BK](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/33/3349ed6ec5d458428cc29e9e861ca13e435781c5e4464c568755556c81542da5.svg) | Färjestad BK | 52 | 21 | 6 | 5 | 20 | 80 | 145 | 131 | 14 |
| 6 | ![Brynäs IF](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/90/90c4c30df1a0111947491ad6f5f6e3ccc8a57db714e3df67dbac366d86c6ace5.svg) | Brynäs IF | 52 | 19 | 8 | 5 | 20 | 78 | 154 | 143 | 11 |
| 7 | ![Luleå Hockey](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/bc/bc239224d8cca806ae4f22311b47596d6936323dcc314fac8ec8685b1fd4cbf8.svg) | Luleå Hockey | 52 | 21 | 5 | 4 | 22 | 77 | 139 | 134 | 5 |
| 8 | ![Malmö Redhawks](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/3c/3cbcaae9b555ea8e902b7a8d7cf3e1fe28b189bc76571bec45cbdaedae418200.svg) | Malmö Redhawks | 52 | 21 | 6 | 2 | 23 | 77 | 143 | 154 | -11 |
| 9 | ![Djurgårdens IF](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/c8/c802a352251fff1518abcaeea772bbfc4b4fac6f029e710501c2fa047fea9b11.svg) | Djurgårdens IF | 52 | 20 | 5 | 3 | 24 | 73 | 136 | 164 | -28 |
| 10 | ![Örebro Hockey](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/57/571535d5e229731de8ce16e0668233f3ecf7bd37696137f3e77d5893dc028320.svg) | Örebro Hockey | 52 | 17 | 4 | 7 | 24 | 66 | 139 | 158 | -19 |
| 11 | ![Linköping HC](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/49/49635a950a4895d5f898649fd95965928fe11eb437a30aabcb99dcfc65c0dfc5.svg) | Linköping HC | 52 | 17 | 4 | 5 | 26 | 64 | 119 | 148 | -29 |
| 12 | ![Timrå IK](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/0a/0a6f5848c13e9137cd20d0bc55342c9acc350863a6186779fb9d438fa83b5143.svg) | Timrå IK | 52 | 17 | 4 | 4 | 27 | 63 | 127 | 148 | -21 |
| 13 | ![HV71](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/cc/ccd25bf4024b023fc5aab9f8bfb889db67d8d713fea357e53fa7831211ae57be.svg) | HV71 | 52 | 15 | 4 | 6 | 27 | 59 | 136 | 172 | -36 |
| 14 | ![Leksands IF](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/85/85b2fa413cc31f71310ec59ed79e00770aa9f643289403318ee331f9fbc77eef.svg) | Leksands IF | 52 | 16 | 2 | 7 | 27 | 59 | 112 | 160 | -48 |
| Data: SHL via fastRhockey \| Viz: sdvplotR |  |  |  |  |  |  |  |  |  |  |  |

## 2. The points race

Each team’s points through the season, in its team color from
[`scale_color_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md).
The logos stand past the last game at each team’s final points, in three
columns so close finishers do not cover each other.

``` r

race <- team_games |>
  arrange(team, date) |>
  group_by(team) |>
  mutate(game = row_number(), points = cumsum(pts)) |>
  ungroup()
# logos rotate through three columns past the last game, so close finishers do not cover each other
ends <- race |>
  filter(game == max(game)) |>
  arrange(desc(points)) |>
  mutate(x = max(game) + c(2.5, 6.5, 10.5)[(row_number() - 1) %% 3 + 1])

# the colour aesthetic goes on the lines only: geom_sdv_logos() would tint the logos with it
ggplot(race, aes(game, points)) +
  geom_line(aes(colour = team), linewidth = 0.8, alpha = 0.85) +
  geom_sdv_logos(aes(x = x, y = points, team = team), data = ends, league = "shl", width = 0.035) +
  scale_color_sdv(league = "shl") +
  scale_x_continuous(breaks = seq(0, 52, 13), limits = c(1, 64)) +
  labs(
    title = "The SHL points race, 2025-26",
    subtitle = "Cumulative points, 3 for a regulation win, 2 for an overtime or shootout win, 1 for an overtime or shootout loss",
    x = "Game",
    y = "Points",
    caption = caption_shl
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )
```

![Line chart of the 14 SHL teams' cumulative points over the 52 games of
the 2025-26 regular season, each line in its team's color, with the team
logos past the last game at each team's final
points.](euro-hockey-viz_files/figure-html/points-race-1.png)

## 3. Goals for and against

Goals per game for and against, with each team’s logo and the league
averages from
[`geom_mean_lines()`](https://mrcaseb.github.io/ggpath/reference/geom_lines.html).
The y axis is reversed, so the best teams sit top right.

``` r

shl_rates <- mutate(shl, gf_pg = gf / gp, ga_pg = ga / gp)

ggplot(shl_rates, aes(gf_pg, ga_pg)) +
  geom_mean_lines(aes(x0 = gf_pg, y0 = ga_pg), colour = "grey50", linetype = "dashed") +
  geom_sdv_logos(aes(team = team), league = "shl", width = 0.07) +
  scale_y_reverse() +
  labs(
    title = "SHL goals for and against, 2025-26",
    subtitle = "Goals per game, regular season (52 games); better defense is higher",
    x = "Goals scored per game",
    y = "Goals allowed per game",
    caption = caption_shl
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))
```

![Scatter plot of the 14 SHL teams' 2025-26 goals scored per game
against goals allowed per game, each team drawn as its logo, with dashed
lines at the league averages and the goals-allowed axis
reversed.](euro-hockey-viz_files/figure-html/goals-scatter-1.png)

## 4. Ligue Magnus points in team colors

The French league’s final table as bars in each team’s color, with its
logo at the end of the bar.

``` r

magnus_pts <- magnus |>
  arrange(points) |>
  mutate(team_id = factor(team_id, levels = team_id))

ggplot(magnus_pts, aes(points, team_id)) +
  geom_col(aes(fill = team_id), width = 0.75) +
  geom_sdv_logos(aes(x = points + 4, team = team_id), league = "magnus", width = 0.05) +
  scale_fill_sdv(league = "magnus") +
  scale_y_discrete(labels = setNames(magnus_pts$team, magnus_pts$team_id)) +
  labs(
    title = "Ligue Magnus points, 2025-26",
    subtitle = "Regular season, 44 games",
    x = "Points",
    y = NULL,
    caption = caption_magnus
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    panel.grid.major.y = element_blank(),
    plot.title = element_text(face = "bold")
  )
```

![Horizontal bar chart of the 12 Ligue Magnus teams' 2025-26
regular-season points, sorted from most to fewest, each bar in its
team's color with the team logo at the end of the
bar.](euro-hockey-viz_files/figure-html/magnus-points-1.png)

## 5. Goals for and against in seven more leagues

Four of these tables come from the same eSports feed and share their
columns (Germany’s DEL, the ICE Hockey League, Britain’s EIHL and
Denmark’s Metal Ligaen). The other three name theirs their own way, and
HockeyAllsvenskan spells three clubs’ codes differently from the index:

``` r

esports <- function(d, league) {
  transmute(d,
    league = league, team_id = as.character(team_id), team = name, games,
    goals_for = as.integer(score1), goals_against = as.integer(score2)
  )
}
# Mora IK, Östersund IK and Nybro Vikings, as the index codes them
ha_codes <- c(MORA = "MIK", "ÖIK" = "OSIK", NVIF = "NYB")

more <- bind_rows(
  esports(fastRhockey::del_standings(2026), "del"),
  esports(fastRhockey::icehl_standings(2026), "icehl"),
  esports(fastRhockey::eihl_standings(2026), "eihl"),
  esports(fastRhockey::metal_standings(2026), "metal"),
  transmute(fastRhockey::ha_standings(2026),
    league = "ha", team_id = coalesce(unname(ha_codes[team_code]), team_code), team = team_code,
    games = games_played, goals_for = goals, goals_against
  ),
  transmute(filter(fastRhockey::liiga_standings(2026), tournament == "runkosarja"), # the regular season
    league = "liiga", team_id = as.character(team_id), team = team_name,
    games, goals_for = goals, goals_against
  ),
  transmute(fastRhockey::nl_standings(2026),
    league = "nl", team_id = as.character(team_id), team = name,
    games = gp, goals_for = g, goals_against = ga
  )
)
```

``` r

hockey_names <- c(
  del = "DEL (Germany)", nl = "National League (Switzerland)", liiga = "Liiga (Finland)",
  ha = "HockeyAllsvenskan (Sweden)", icehl = "ICE Hockey League", eihl = "EIHL (Britain)",
  metal = "Metal Ligaen (Denmark)"
)
more <- more |>
  mutate(gf_pg = goals_for / games, ga_pg = goals_against / games) |>
  # one league at a time: an id means something only inside its own league
  mutate(known = !is.na(sdv_resolve(team_id, league[1], id_system = "team_id")), .by = league)

scoring <- more |>
  summarise(teams = n(), games = games[1], goals = 2 * mean(gf_pg), .by = league) |>
  mutate(label = sprintf("%s\n%.1f goals a game", hockey_names[league], goals)) |>
  arrange(goals)
more <- mutate(more, label = factor(scoring$label[match(league, scoring$league)], levels = scoring$label))

filter(more, !known)$team
#> [1] "Dresdner Eislöwen"
```

One club isn’t in the index, the Dresdner Eislöwen, promoted to the DEL
in 2025. It stays a grey dot. The panels run from the lowest-scoring
league to the highest:

``` r

ggplot(more, aes(gf_pg, ga_pg)) +
  # the reversed axis turns the line of equal goals over
  geom_abline(slope = -1, intercept = 0, colour = "grey80", linetype = "dashed") +
  geom_point(data = filter(more, !known), colour = "grey55", size = 3) +
  lapply(names(hockey_names), \(key) {
    geom_sdv_logos(aes(team = team_id), data = filter(more, league == key, known), league = key, id_system = "team_id", width = 0.11)
  }) +
  facet_wrap(~label, ncol = 3) +
  scale_x_continuous(expand = expansion(mult = 0.1)) +
  scale_y_reverse(expand = expansion(mult = 0.1)) +
  labs(
    title = "Goals for and against in seven European leagues, 2025-26",
    subtitle = "Per game, regular season; above the dashed line a team outscored its opponents",
    x = "Goals scored per game",
    y = "Goals allowed per game (better defense is higher)",
    caption = "Data: league data services via fastRhockey | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"),
    plot.title = element_text(face = "bold")
  )
```

![Seven panels, one per league in order of scoring, each plotting its
teams' 2025-26 goals scored per game against goals allowed per game with
the team logo as the point. The Metal Ligaen's teams are spread the
widest.](euro-hockey-viz_files/figure-html/seven-leagues-1.png)

## 6. The Czech and Swiss federations’ clubs

`"elh"` is the Czech Extraliga. `"sihf"` is the National League’s 14
clubs again, for data that comes from the Swiss federation, whose
service refused the machine the snapshots were taken on. Here are the
logos alone, by name:

``` r

wall_leagues <- c(elh = "Czech Extraliga", sihf = "Swiss federation")
wall <- lapply(names(wall_leagues), \(key) {
  arrange(sdv_teams(key), name) |>
    transmute(league = key, label = wall_leagues[[key]], team_id, x = row_number())
}) |>
  bind_rows()

ggplot(wall, aes(x, label)) +
  lapply(names(wall_leagues), \(key) {
    geom_sdv_logos(aes(team = team_id), data = filter(wall, league == key), league = key, id_system = "team_id", width = 0.05)
  }) +
  scale_x_continuous(expand = expansion(add = 0.6)) +
  labs(x = NULL, y = NULL, caption = "Viz: sdvplotR") +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), axis.text.x = element_blank())
```

![Two rows of team logos: the Czech Extraliga's clubs and the Swiss
federation's clubs.](euro-hockey-viz_files/figure-html/logo-wall-1.png)

## 7. Recipe: when is a top-six place safe?

**The brief:** your SHL team is fourth at the halfway point. Sixth or
better means a week off and a place in the quarterfinals. You’d like to
book the trip now, while it’s cheap. How often does a team in fourth
hold on?

**The data:** the seven seasons from 2018-19 to 2024-25. Rank the teams
after 26 of their 52 games, on points and then goal difference, and
count how many in each place finished in the top six. The counts below
come from the Python version of this recipe, [European hockey in
sdvplot](https://sdvplot.sportsdataverse.org/docs/tutorials/leagues/european-hockey),
which downloads those 2,548 games and shows every step.

``` r

# one team a season in each place, so each count is out of 7
halfway <- tibble(place = 1:14, top_six = c(7, 7, 6, 4, 4, 4, 4, 3, 3, 0, 0, 0, 0, 0)) |>
  mutate(held = top_six / 7)
stopifnot(sum(halfway$top_six) == 6 * 7)
```

**The test:** 2025-26 is not in those counts, so it can check them.
`team_games` from above has every game. The table after 26:

``` r

now <- team_games |>
  arrange(team, date) |>
  group_by(team) |>
  slice_head(n = 26) |>
  summarise(points = sum(pts), diff = sum(gf - ga)) |>
  arrange(desc(points), desc(diff)) |>
  mutate(place = row_number(), cushion = points - points[place == 7]) |>
  left_join(select(shl, team, name, finish = rank), by = "team")

now |>
  select(place, name, points, cushion, finish) |>
  head(10) |>
  knitr::kable()
```

| place | name           | points | cushion | finish |
|------:|:---------------|-------:|--------:|-------:|
|     1 | Frölunda HC    |     64 |      25 |      2 |
|     2 | Skellefteå AIK |     51 |      12 |      1 |
|     3 | Rögle BK       |     49 |      10 |      4 |
|     4 | Växjö Lakers   |     47 |       8 |      3 |
|     5 | Djurgårdens IF |     42 |       3 |      9 |
|     6 | Malmö Redhawks |     41 |       2 |      8 |
|     7 | Färjestad BK   |     39 |       0 |      5 |
|     8 | Timrå IK       |     37 |      -2 |     12 |
|     9 | Brynäs IF      |     34 |      -5 |      6 |
|    10 | Örebro Hockey  |     34 |      -5 |     10 |

**The chart:** bars for the seven past seasons, and on top the 2025-26
teams in the places they held at halfway. The faded logos missed the top
six.

``` r

now <- left_join(now, halfway, by = "place")

ggplot(halfway, aes(place, held)) +
  geom_col(aes(fill = place <= 6), width = 0.75) +
  geom_sdv_logos(aes(y = held + 0.08, team = team), data = filter(now, finish <= 6), league = "shl", width = 0.05) +
  geom_sdv_logos(
    aes(y = held + 0.08, team = team),
    data = filter(now, finish > 6), league = "shl", width = 0.05, alpha = 0.3
  ) +
  scale_fill_manual(values = c(`TRUE` = "#1d3557", `FALSE` = "#b9c4d0"), guide = "none") +
  scale_x_continuous(breaks = 1:14) +
  scale_y_continuous(breaks = seq(0, 1, 0.25), labels = c("0%", "25%", "50%", "75%", "100%"), limits = c(0, 1.15)) +
  labs(
    title = "When is a top-six place safe?",
    subtitle = "Bars: SHL 2018-19 to 2024-25. Logos: 2025-26 teams at halfway, faded if they missed the top six",
    x = "Place in the table after 26 of 52 games",
    y = "Finished in the top six",
    caption = caption_shl
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    plot.title = element_text(face = "bold")
  )
```

![Bar chart of how often SHL teams finished in the top six by their
place at halfway, 2018-19 to 2024-25: always from first and second, 86%
from third, 57% from fourth to seventh, 43% from eighth and ninth, never
from tenth or lower. The 2025-26 teams' logos stand on the bars, faded
for the teams that missed the top
six.](euro-hockey-viz_files/figure-html/halfway-chart-1.png)

**The answer:** not often enough to book. Fourth place at halfway
finished in the top six in four seasons of seven, no better than fifth,
sixth or seventh. Look at the cushion instead: in games 20 to 28 of
those seasons, top-six teams within three points of seventh stayed up
55% of the time, and teams further clear did so 78% to 90% of the time.
2025-26 went the same way. The four teams at least eight points clear
all made it, and the two within three points of seventh, Djurgården and
Malmö, did not.

**Before you rely on it:** this is seven seasons, one team per place in
each. Even a cushion of ten points or more was lost about one time in
ten at that stage. Teams are compared after the same number of games, so
the table on a given date can look a little different.

## More leagues

fastRhockey reads the Czech Extraliga’s games and tables too
(`elh_*()`). It also reads the KHL and the VHL, which the index doesn’t
have yet. For the leagues of North America see
[NHL](https://sdvplotR.sportsdataverse.org/articles/nhl-viz.md) and
[junior and minor-league
hockey](https://sdvplotR.sportsdataverse.org/articles/junior-hockey-viz.md).

## Related articles

- [Leagues and
  Identifiers](https://sdvplotR.sportsdataverse.org/articles/leagues-and-identifiers.md)
- [International Basketball
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/intl-basketball-viz.md)
- [NHL
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/nhl-viz.md)
- [Getting
  Started](https://sdvplotR.sportsdataverse.org/articles/getting-started.md)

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
