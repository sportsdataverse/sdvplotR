# Junior Hockey Visualizations

On this page

sdvplotR has the teams of fifteen junior hockey leagues, from the three
that make up the CHL to the ones that feed them. This page draws:

- a logo wall of all fifteen;
- the OHL’s best teams by goal difference;
- a rink for the best team in each CHL league;
- who plays the most back-to-back nights in the WHL;
- what a second game in two nights costs.

``` r

library(sdvplotR)
library(ggplot2)
library(dplyr)
library(gt)
```

## 1. Fifteen leagues at a glance

Team ids are each league’s own, from its HockeyTech pages, and
`id_system = "team_id"` reads them. Up to ten teams from each:

``` r

junior <- c(
  ohl = "Ontario (OHL)", whl = "Western (WHL)", qmjhl = "Quebec Maritimes (QMJHL)",
  ushl = "United States (USHL)", bchl = "British Columbia (BCHL)", ajhl = "Alberta (AJHL)",
  sjhl = "Saskatchewan (SJHL)", mjhl = "Manitoba (MJHL)", ojhl = "Ontario Junior A (OJHL)",
  cchl = "Central Canada (CCHL)", nojhl = "Northern Ontario (NOJHL)", mhl = "Maritime (MHL)",
  gojhl = "Greater Ontario (GOJHL)", vijhl = "Vancouver Island (VIJHL)", kijhl = "Kootenay (KIJHL)"
)
wall <- lapply(names(junior), \(league) {
  teams <- arrange(sdv_teams(league), name)
  tibble(league, label = junior[[league]], team_id = head(teams$team_id, 10)) |> mutate(x = row_number())
}) |>
  bind_rows()

ggplot(wall, aes(x, label)) +
  # one layer per league: a geom takes one `league`
  lapply(names(junior), \(key) {
    geom_sdv_logos(
      aes(team = team_id),
      data = filter(wall, league == key), league = key, id_system = "team_id", height = 0.045
    )
  }) +
  scale_x_continuous(limits = c(0.5, 10.5)) +
  scale_y_discrete(limits = rev(unname(junior))) +
  labs(title = "Fifteen junior leagues, up to ten teams each", x = NULL, y = NULL, caption = "Viz: sdvplotR") +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), axis.text.x = element_blank(), plot.title = element_text(face = "bold"))
```

![A grid of junior hockey team logos, one row for each of 15 leagues
from the OHL to the Kootenay league, up to ten teams in
each.](junior-hockey-viz_files/figure-html/logo-wall-1.png)

## Load the season

[fastRhockey](https://fastRhockey.sportsdataverse.org) reads the CHL’s
three leagues. Each schedule has a row per game with its score. The
Python page reads all fifteen.

``` r

season <- 2026 # the season that ended in 2026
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
```

These calls are read from a snapshot taken on December 23, 2026, because
the site does not call the leagues’ data service when it is built.
`data-raw/article_fixtures.R` takes it with the same code.

Next, one row for each team and game. The schedules also list a few
games against teams from another league, so keep the teams that played
at least 20.

``` r

sides <- bind_rows(
  transmute(games, league, game_id, date, team_id = home_id, team = home, goals = home_goals, against = away_goals),
  transmute(games, league, game_id, date, team_id = away_id, team = away, goals = away_goals, against = home_goals)
) |>
  filter(n() >= 20, .by = c(league, team_id)) |>
  arrange(date, game_id) |>
  mutate(second_night = coalesce(date - lag(date) == 1, FALSE), .by = c(league, team_id))
clubs <- sides |>
  summarise(
    team = last(team), gp = n(), w = sum(goals > against), gf = sum(goals), ga = sum(against),
    second_nights = sum(second_night), .by = c(league, team_id)
  ) |>
  mutate(l = gp - w, pct = w / gp, diff = gf - ga)
count(clubs, league, name = "teams")
#>   league teams
#> 1    ohl    20
#> 2  qmjhl    18
#> 3    whl    23
```

## 2. A standings table

From the results alone. The league gives a point for an overtime loss,
which a final score doesn’t show, so this one sorts by the share of
games won.

``` r

clubs |>
  filter(league == "ohl") |>
  arrange(desc(pct), desc(diff)) |>
  head(10) |>
  select(team_id, team, gp, w, l, pct, gf, ga, diff) |>
  gt() |>
  gt_sdv_logos(columns = team_id, league = "ohl", id_system = "team_id", height = 28) |>
  fmt_number(pct, decimals = 3) |>
  fmt_number(diff, decimals = 0, force_sign = TRUE) |>
  cols_label(
    team_id = "", team = "Team", gp = "GP", w = "W", l = "L", pct = "Win share", gf = "GF", ga = "GA", diff = "DIFF"
  ) |>
  tab_header(
    title = "The OHL's top ten, 2025-26",
    subtitle = "Regular season, overtime and shootout losses counted as losses"
  ) |>
  tab_source_note("Data: HockeyTech via fastRhockey | Viz: sdvplotR") |>
  gt_theme_athletic()
```

| The OHL's top ten, 2025-26 |  |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|----|
| Regular season, overtime and shootout losses counted as losses |  |  |  |  |  |  |  |  |
|  | Team | GP | W | L | Win share | GF | GA | DIFF |
| ![Brantford Bulldogs](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/a0/a0f27c6b206c4b16cbabb448076a511f6eccf9a230f9bfcc48e66b20a406c50f.png) | Brantford Bulldogs | 68 | 48 | 20 | 0.706 | 296 | 190 | +106 |
| ![Ottawa 67's](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/0c/0c3353cc9b08c20010dc1295eec4664919227439c5b3efaa641587d0c89497f4.png) | Ottawa 67's | 68 | 47 | 21 | 0.691 | 265 | 160 | +105 |
| ![Kitchener Rangers](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/07/078d1bd1665eba79d035d8abaf746a95cb4b1ae0f4a0bbf119fdadb12e22aa24.png) | Kitchener Rangers | 68 | 47 | 21 | 0.691 | 261 | 179 | +82 |
| ![Barrie Colts](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/0a/0aa679b0ef7ac2e724303c410f787761b9a48367fc6549779ec6b73b889817db.png) | Barrie Colts | 68 | 45 | 23 | 0.662 | 246 | 194 | +52 |
| ![Windsor Spitfires](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/fe/fe10fdf6b9e756bc1cdf138b8a44bcda565f0c337960a6b108f7a202dc0177c5.png) | Windsor Spitfires | 68 | 44 | 24 | 0.647 | 264 | 173 | +91 |
| ![Flint Firebirds](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/9a/9a6af39bd980095e315b3667af55939bdb0b2cc5dfcbb872b94da998c8818d79.png) | Flint Firebirds | 68 | 44 | 24 | 0.647 | 261 | 199 | +62 |
| ![London Knights](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/da/dae45a05e82da5487989fc09a4c4d4f8111d0457b1a59abfe010c129f6b25035.png) | London Knights | 68 | 40 | 28 | 0.588 | 242 | 207 | +35 |
| ![Peterborough Petes](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/4b/4b18d2e05cd855a07ef9d5832c57d3aeb22dd9564147ad7d906dea46cc122366.png) | Peterborough Petes | 68 | 40 | 28 | 0.588 | 235 | 231 | +4 |
| ![Soo Greyhounds](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/7a/7a03e9931fbba7260736f7cebb49b1260344855ea0a5ab9375d101da5b0b555d.png) | Soo Greyhounds | 68 | 39 | 29 | 0.574 | 251 | 204 | +47 |
| ![North Bay Battalion](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/8a/8ab29447a912a84d5bebaf62fa800a671b5b8c76389904e2326c3443e2d52849.png) | North Bay Battalion | 68 | 38 | 30 | 0.559 | 237 | 215 | +22 |
| Data: HockeyTech via fastRhockey \| Viz: sdvplotR |  |  |  |  |  |  |  |  |

## 3. Home ice

[`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
has a rink for each of the CHL’s three leagues and for the USHL. The
team’s logo goes at center ice. These are the three with the best win
share:

``` r

best <- slice_max(clubs, pct, n = 1, by = league)
for (row in seq_len(nrow(best))) {
  rink <- sdv_surface(best$league[row], best$team[row], center_logo = TRUE)
  # the QMJHL's feed writes "Moncton, Wildcats"
  print(rink + labs(title = paste0(toupper(best$league[row]), ": ", sub(",", "", best$team[row]))))
}
```

![The OHL rink with the logo of the league's best 2025-26 team at center
ice.](junior-hockey-viz_files/figure-html/rinks-1.png)![The WHL rink
with the logo of the league's best 2025-26 team at center
ice.](junior-hockey-viz_files/figure-html/rinks-2.png)![The QMJHL rink
with the logo of the league's best 2025-26 team at center
ice.](junior-hockey-viz_files/figure-html/rinks-3.png)

## 4. Who plays on back-to-back nights?

The share of each WHL team’s games that came the night after another
one. That sets up the recipe.

``` r

whl <- filter(clubs, league == "whl") |>
  mutate(share = 100 * second_nights / gp, team = reorder(team, share))

ggplot(whl, aes(share, team)) +
  geom_col(fill = "#4a7ba6", width = 0.7) +
  geom_sdv_logos(aes(x = share + 1.6, team = team_id), league = "whl", id_system = "team_id", height = 0.04) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.06)), labels = \(share) paste0(share, "%")) +
  labs(
    title = "Games played the night after another, WHL 2025-26", x = NULL, y = NULL,
    caption = "Data: HockeyTech via fastRhockey | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold"), plot.title.position = "plot"
  )
```

![Horizontal bars of the share of each WHL team's 2025-26 games that
came the night after another game, in order, with each team's logo at
the end of its
bar.](junior-hockey-viz_files/figure-html/back-to-back-1.png)

Across the leagues it’s 37% in the WHL, 37% in the QMJHL and 32% in the
OHL.

## 5. Recipe: what does a second game in two nights cost?

**The brief:** it’s Saturday, and you’re writing the preview. The
visitors played last night, two hours down the road, and the home team
didn’t. Everyone in the building will say tired legs. You’d like to give
your readers a number: how many goals is a night off worth, and how much
does it move the odds?

**The data:** 34,988 games from all fifteen leagues since 2021-22,
sorted by who had played the night before. The numbers below come from
the Python version of this recipe, [Junior hockey in
sdvplot](https://sdvplot.sportsdataverse.org/docs/tutorials/leagues/junior-hockey#recipe-what-does-a-second-game-in-two-nights-cost),
which downloads those seasons and shows every step.

``` r

last_night <- tibble(
  who = c("Neither", "Only the visitors", "Only the home team", "Both"),
  games = c(19670, 5084, 2789, 7445),
  home_won = c(0.546, 0.577, 0.500, 0.545),
  margin = c(0.38, 0.62, 0.02, 0.33) # goals the home team won by, on average
)
stopifnot(sum(last_night$games) == 34988)
```

**The chart:** how often the home team won. The bars show the range that
this many games leaves open.

``` r

ggplot(last_night, aes(100 * home_won, reorder(who, home_won), colour = who)) +
  geom_vline(xintercept = 50, linetype = "dashed", colour = "grey70") +
  geom_linerange(
    aes(
      xmin = 100 * (home_won - 1.96 * sqrt(home_won * (1 - home_won) / games)),
      xmax = 100 * (home_won + 1.96 * sqrt(home_won * (1 - home_won) / games))
    ),
    linewidth = 3, alpha = 0.3
  ) +
  geom_point(size = 4.5) +
  geom_text(
    aes(label = sprintf("%.1f%% of %s", 100 * home_won, format(games, big.mark = ",", trim = TRUE))),
    vjust = -1.3, colour = "grey15", size = 3.6
  ) +
  scale_colour_manual(
    values = c(
      "Only the visitors" = "#2a7f62", "Only the home team" = "#c8553d", Neither = "#6b7280", Both = "#6b7280"
    ),
    guide = "none"
  ) +
  labs(
    title = "Who played last night?", x = "Home team won (%)", y = NULL,
    caption = "15 junior leagues, 2021-22 to 2025-26. Data: HockeyTech | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )
```

![Four points with ranges showing how often the home team won in junior
hockey: 57.7 percent when only the visitors had played the night before,
54.6 when neither team had, 54.5 when both had and 50.0 when only the
home team had.](junior-hockey-viz_files/figure-html/last-night-1.png)

**The test:** schedules aren’t dealt at random. If weak teams played
more back-to-backs, that alone would draw this picture. So the Python
page rates every team before each game and takes the ratings out. From
2021-22 to 2024-25 a second night cost 0.28 goals against a rested team
of the same rating, give or take 0.07, and home ice was worth 0.36. In
2025-26 on its own, a season those numbers hadn’t seen, the cost was
0.27, give or take 0.15.

**The answer:** about a quarter of a goal. Tired visitors add about
three points to the home team’s chances (57.7% against 54.6%), and a
tired home team loses its home edge (50.0%).

**Before you rely on it:** this is a nudge to a forecast and never a
reason on its own to pick a side. One junior game lands almost three
goals from any forecast, and adding rest to the 2025-26 forecasts barely
moved that. The schedule doesn’t say who slept at home, so a second
night on the road mixes tired legs with a bus trip, and it doesn’t say
who was in goal, so a rested backup’s bad night counts too. All fifteen
leagues share one number here, and yours may differ. Margins include
overtime winners and empty-net goals.

## Related articles

- [European
  Hockey](https://sdvplotR.sportsdataverse.org/articles/euro-hockey-viz.md)
- [NHL
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/nhl-viz.md)
- [PWHL
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/pwhl-viz.md)
- [Leagues and
  Identifiers](https://sdvplotR.sportsdataverse.org/articles/leagues-and-identifiers.md)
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
