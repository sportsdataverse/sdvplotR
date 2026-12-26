# Spring Football, the Minors and College Diamonds

On this page

Leagues that play in the shadow of a bigger one:

- a wall of logos from eight of them;
- four seasons of spring football;
- offense and defense in the G League;
- runs scored and allowed in Triple-A;
- a recipe: does baseball’s rule for turning runs into wins work for
  softball?

All of it comes from public JSON, ESPN’s and MLB’s, so there is no
package to install. [baseballr](https://baseballr.sportsdataverse.org),
[hoopR](https://hoopR.sportsdataverse.org) and
[cfbfastR](https://cfbfastR.sportsdataverse.org) have readers for the
college and major-league side of these sports.

``` r

library(sdvplotR)
library(ggplot2)
library(dplyr)
library(gt)
```

## 1. Eight leagues at a glance

`id_system = "team_id"` reads each league’s own ids: MLB’s for the minor
leagues, ESPN’s for most of the others. The AAF folded in 2019, and the
USFL and the XFL merged into the UFL after 2023. Their logos stay in the
index.

``` r

wall_leagues <- c(
  ufl = "UFL", xfl = "XFL (2020, 2023)", usfl = "USFL (2022 to 2023)", aaf = "AAF (2019)",
  nbagl = "NBA G League", milb = "Minor-league baseball",
  ncaa_baseball = "College baseball", ncaa_softball = "College softball"
)
wall <- lapply(names(wall_leagues), \(key) {
  teams <- arrange(sdv_teams(key), name)
  tibble(
    league = key, label = sprintf("%s\n%d teams", wall_leagues[[key]], nrow(teams)),
    # eight teams spread over the alphabet
    team_id = teams$team_id[unique(round(seq(1, nrow(teams), length.out = 8)))]
  ) |>
    mutate(x = row_number())
}) |>
  bind_rows()

ggplot(wall, aes(x, label)) +
  # one layer per league: a geom takes one `league`
  lapply(names(wall_leagues), \(key) {
    geom_sdv_logos(
      aes(team = team_id),
      data = filter(wall, league == key), league = key, id_system = "team_id", height = 0.085
    )
  }) +
  scale_x_continuous(expand = expansion(add = 0.6)) +
  scale_y_discrete(limits = rev(unique(wall$label))) +
  labs(title = "Eight leagues, eight teams each", x = NULL, y = NULL, caption = "Viz: sdvplotR") +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), axis.text.x = element_blank(), plot.title = element_text(face = "bold"))
```

![A grid of team logos, one row for each of eight leagues: the UFL, the
XFL, the USFL, the AAF, the G League, minor-league baseball, college
baseball and college softball, eight teams in
each.](spring-minor-leagues-viz_files/figure-html/logo-wall-1.png)

## Load the standings

``` r

espn <- function(path, season) {
  page <- jsonlite::fromJSON(
    paste0("https://site.api.espn.com/apis/v2/sports/", path, "/standings?season=", season),
    simplifyVector = FALSE
  )
  groups <- if (length(page$children)) page$children else list(page)
  bind_rows(lapply(groups, \(group) {
    bind_rows(lapply(group$standings$entries, \(entry) {
      stat <- \(name) Find(\(s) identical(s$name, name), entry$stats)$value
      tibble(
        group = group$name, team_id = entry$team$id, team = entry$team$displayName,
        wins = stat("wins"), losses = stat("losses"),
        pointsFor = stat("pointsFor"), pointsAgainst = stat("pointsAgainst")
      )
    }))
  }))
}

spring <- bind_rows(
  espn("football/xfl", 2023) |> mutate(league = "xfl", season = 2023),
  lapply(2024:2026, \(year) espn("football/ufl", year) |> mutate(league = "ufl", season = year))
)
gleague <- espn("basketball/nba-development", 2026) # season is the END year
diamond <- bind_rows(
  ncaa_baseball = espn("baseball/college-baseball", 2026),
  ncaa_softball = espn("baseball/college-softball", 2026),
  .id = "league"
) |>
  distinct(league, team_id, .keep_all = TRUE)

# Triple-A: the International League is 117, the Pacific Coast League 112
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
```

These calls are read from a snapshot taken on December 26, 2026, because
the site does not call the two services when it is built.
`data-raw/article_fixtures.R` takes it with the same code. Every id is
in the index:

``` r

in_index <- function(d, league) !anyNA(sdv_resolve(d$team_id, league, id_system = "team_id"))
c(
  xfl = in_index(filter(spring, league == "xfl"), "xfl"),
  ufl = in_index(filter(spring, league == "ufl"), "ufl"),
  nbagl = in_index(gleague, "nbagl"),
  milb = in_index(triple_a, "milb"),
  ncaa_baseball = in_index(filter(diamond, league == "ncaa_baseball"), "ncaa_baseball"),
  ncaa_softball = in_index(filter(diamond, league == "ncaa_softball"), "ncaa_softball")
)
#>           xfl           ufl         nbagl          milb ncaa_baseball 
#>          TRUE          TRUE          TRUE          TRUE          TRUE 
#> ncaa_softball 
#>          TRUE
```

## 2. Four springs of football

Ten games a team, one panel per season. Two leagues means two
[`geom_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_logos.md)
layers, and each one reads its own league’s logo for a team that played
in both.

``` r

spring <- spring |>
  mutate(
    margin = (pointsFor - pointsAgainst) / (wins + losses),
    panel = paste(toupper(league), season)
  )
spring$panel <- factor(spring$panel, levels = unique(spring$panel[order(spring$season)]))

ggplot(spring, aes(margin, wins)) +
  geom_vline(xintercept = 0, colour = "grey75", linetype = "dashed") +
  lapply(c("xfl", "ufl"), \(key) {
    geom_sdv_logos(aes(team = team_id), data = filter(spring, league == key), league = key, id_system = "team_id", width = 0.115)
  }) +
  facet_wrap(~panel) +
  scale_x_continuous(expand = expansion(mult = 0.1)) +
  scale_y_continuous(breaks = seq(0, 10, 2), limits = c(0, 10)) +
  labs(
    title = "Spring football, 2023 to 2026",
    subtitle = "Wins in a ten-game regular season by average point margin",
    x = "Points scored minus points allowed, per game", y = "Wins",
    caption = "Data: ESPN, whose 2023 XFL table leaves out the Arlington Renegades | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"),
    plot.title = element_text(face = "bold")
  )
```

![Four panels, the XFL in 2023 and the UFL in 2024, 2025 and 2026, each
plotting its teams' wins against their point margin per game, with the
team logo as the
point.](spring-minor-leagues-viz_files/figure-html/spring-football-1.png)

## 3. The G League’s offenses and defenses

The 2025-26 regular season, with the league averages from
[`geom_mean_lines()`](https://mrcaseb.github.io/ggpath/reference/geom_lines.html):

``` r

gleague |>
  mutate(games = wins + losses, ppg = pointsFor / games, opp_ppg = pointsAgainst / games) |>
  ggplot(aes(ppg, opp_ppg)) +
  geom_mean_lines(aes(x0 = ppg, y0 = opp_ppg), colour = "grey50", linetype = "dashed") +
  geom_sdv_logos(aes(team = team_id), league = "nbagl", id_system = "team_id", width = 0.05) +
  scale_y_reverse() +
  labs(
    title = "NBA G League offense and defense, 2025-26",
    subtitle = "Points per game, regular season; better defense is higher",
    x = "Points scored per game", y = "Points allowed per game", caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"))
```

![Scatter plot of the 31 G League teams' 2025-26 points scored per game
against points allowed per game, each team drawn as its logo, with
dashed lines at the league averages and the points-allowed axis
reversed.](spring-minor-leagues-viz_files/figure-html/gleague-1.png)

## 4. Triple-A: two leagues, two run environments

MLB’s team ids are the index’s for the minors, all 30 Triple-A clubs
under one league, `"milb"`:

``` r

triple_a <- triple_a |>
  mutate(
    games = wins + losses, scored = runs / games, allowed = runs_allowed / games,
    circuit = if_else(league_id == 117, "International League", "Pacific Coast League")
  )
runs_a_game <- triple_a |>
  summarise(scored = sum(runs) / sum(games), .by = circuit)

ggplot(triple_a, aes(scored, allowed)) +
  # the reversed axis turns the line of equal runs over
  geom_abline(slope = -1, intercept = 0, colour = "grey70", linetype = "dashed") +
  geom_sdv_logos(aes(team = team_id), league = "milb", id_system = "team_id", width = 0.09) +
  facet_wrap(~circuit) +
  scale_x_continuous(expand = expansion(mult = 0.08)) +
  scale_y_reverse(expand = expansion(mult = 0.08)) +
  labs(
    title = "Triple-A runs scored and allowed, 2026",
    subtitle = "Per game; above the dashed line a club outscored its opponents",
    x = "Runs scored per game", y = "Runs allowed per game",
    caption = "Data: MLB Stats API | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"),
    plot.title = element_text(face = "bold")
  )
```

![Two panels, the International League and the Pacific Coast League,
each plotting its clubs' 2026 runs scored per game against runs allowed
per game with the club logo as the point. The Pacific Coast League's
clubs score and allow
more.](spring-minor-leagues-viz_files/figure-html/triple-a-1.png)

A Pacific Coast League club scored 5.7 runs a game and an International
League club 5.1, so compare a prospect’s numbers within the league
first.

## 5. Recipe: does baseball’s run rule work in softball?

**The brief:** you run a college softball team that has scored 300 runs,
allowed 200 and won fewer games than you think it should have. Baseball
has a rule for that. A team’s winning percentage is close to R^k /
(R^k + RA^k), where R is runs scored, RA runs allowed and *k* is 1.83.
Can you use it?

**The data:** the 2026 records, runs scored and runs allowed of every
college baseball and softball team in ESPN’s standings with 30 games or
more.

**The test:** find the *k* that misses the real records by the least,
for each sport. To keep it honest, split the teams into ten groups and
score each group with a *k* fitted on the other nine.

``` r

teams <- diamond |>
  filter(wins + losses >= 30, pointsFor > 0, pointsAgainst > 0) |>
  mutate(pct = wins / (wins + losses))

expected <- function(k, d) d$pointsFor^k / (d$pointsFor^k + d$pointsAgainst^k)
best_k <- function(d) optimize(\(k) mean((d$pct - expected(k, d))^2), c(0.5, 4))$minimum

set.seed(2026)
fits <- bind_rows(lapply(c("ncaa_baseball", "ncaa_softball"), \(key) {
  d <- filter(teams, league == key)
  fold <- sample(rep(1:10, length.out = nrow(d)))
  unseen <- unlist(lapply(1:10, \(f) {
    (d$pct[fold == f] - expected(best_k(d[fold != f, ]), d[fold == f, ]))^2
  }))
  tibble(
    league = key, teams = nrow(d), k = best_k(d),
    # 80% range: refit on teams drawn again with replacement
    low = quantile(replicate(500, best_k(slice_sample(d, prop = 1, replace = TRUE))), 0.1),
    high = quantile(replicate(500, best_k(slice_sample(d, prop = 1, replace = TRUE))), 0.9),
    fitted_miss = sqrt(mean(unseen)), baseball_miss = sqrt(mean((d$pct - expected(1.83, d))^2))
  )
}))
```

``` r

fits |>
  mutate(sport = c("College baseball", "College softball"), range = sprintf("%.2f to %.2f", low, high)) |>
  select(sport, teams, k, range, fitted_miss, baseball_miss) |>
  gt() |>
  cols_label(
    sport = "", teams = "Teams", k = "Best k", range = "80% range",
    fitted_miss = "Miss, best k", baseball_miss = "Miss, 1.83"
  ) |>
  fmt_number(k, decimals = 2) |>
  fmt_percent(c(fitted_miss, baseball_miss), decimals = 1) |>
  tab_header(
    title = "Turning runs into wins",
    subtitle = "Miss: typical error in winning percentage, on teams the fit hasn't seen"
  ) |>
  tab_source_note("Data: ESPN | Table: sdvplotR") |>
  gt_theme_sdv()
```

| Turning runs into wins |  |  |  |  |  |
|----|----|----|----|----|----|
| Miss: typical error in winning percentage, on teams the fit hasn't seen |  |  |  |  |  |
|  | Teams | Best k | 80% range | Miss, best k | Miss, 1.83 |
| College baseball | 142 | 1.75 | 1.67 to 1.82 | 4.7% | 4.7% |
| College softball | 100 | 1.45 | 1.38 to 1.52 | 4.5% | 5.6% |
| Data: ESPN \| Table: sdvplotR |  |  |  |  |  |

``` r

softball <- filter(teams, league == "ncaa_softball") |>
  mutate(share = pointsFor / (pointsFor + pointsAgainst))
curve <- \(k, name) tibble(
  share = seq(min(softball$share), max(softball$share), length.out = 200),
  pct = share^k / (share^k + (1 - share)^k), rule = name
)
k_softball <- fits$k[fits$league == "ncaa_softball"]
curves <- bind_rows(
  curve(1.83, "Baseball's 1.83"), curve(k_softball, sprintf("Softball's %.2f", k_softball))
)
standouts <- slice_max(softball, share, n = 15)

ggplot(softball, aes(share, pct)) +
  geom_point(data = anti_join(softball, standouts, by = "team_id"), colour = "grey75", size = 1.8) +
  geom_line(aes(colour = rule), data = curves, linewidth = 1) +
  geom_sdv_logos(aes(team = team_id), data = standouts, league = "ncaa_softball", id_system = "team_id", width = 0.042) +
  scale_colour_manual(values = c("#8d99ae", "#d1495b"), name = NULL) +
  scale_x_continuous(labels = scales::label_percent()) +
  scale_y_continuous(labels = scales::label_percent()) +
  labs(
    title = "Baseball's rule expects too much of a big softball margin",
    subtitle = "Share of a team's games' runs that it scored, against its record, 2026",
    x = "Share of runs scored", y = "Winning percentage", caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.minor = element_blank(), legend.position = "top", legend.justification = "left",
    plot.title = element_text(face = "bold")
  )
```

![College softball teams' share of runs plotted against winning
percentage in 2026, with two curves. Baseball's curve runs too high for
the best teams and the fitted softball curve passes through them. The
fifteen teams that outscored opponents by the most are drawn as logos,
the rest as grey
dots.](spring-minor-leagues-viz_files/figure-html/softball-chart-1.png)

**The answer:** not as it is. Use 1.45 for college softball. Your 300
and 200 runs are worth a 64% record, not the 68% that baseball’s number
promises. In college baseball the best fit, 1.75, is close to 1.83 and
barely beats it.

**Before you rely on it:** this is one season, and ESPN’s standings list
129 softball teams, not all of Division I. A likely reason for the gap
is the run rule, which ends a softball game early and piles the runs of
a rout onto one win, but the standings can’t show that. The typical miss
is still 4 points, two or three games in a 55-game season.

## Related articles

- [College Football
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/cfb-viz.md)
- [NBA
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/nba-viz.md)
- [MLB
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/mlb-viz.md)
- [CFL
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/cfl-viz.md)
- [Leagues and
  Identifiers](https://sdvplotR.sportsdataverse.org/articles/leagues-and-identifiers.md)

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
