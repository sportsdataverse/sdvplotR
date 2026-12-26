# Women's, Minor-League and College Hockey

On this page

Hockey in North America beyond the NHL and the junior leagues:

- a wall of logos from eight leagues;
- the PWHL’s 2025-26 table in team colors;
- goals for and against in the AHL;
- men’s and women’s college hockey so far in 2026-27;
- a recipe: how much of an AHL season carries over to the next.

The PWHL and AHL data come from
[fastRhockey](https://fastRhockey.sportsdataverse.org), the college
records from ESPN’s public JSON. For the junior leagues see [Junior
Hockey
Visualizations](https://sdvplotR.sportsdataverse.org/articles/junior-hockey-viz.md).

``` r

library(sdvplotR)
library(ggplot2)
library(dplyr)
library(gt)
```

## 1. Eight leagues at a glance

`id_system = "team_id"` reads each league’s own ids. `"chl"` holds the
Canadian Hockey League’s clubs as its umbrella site numbers them, for
the Memorial Cup. The PHF closed in 2023, and its logos stay in the
index.

``` r

wall_leagues <- c(
  pwhl = "PWHL", phf = "PHF (to 2023)", ahl = "AHL", echl = "ECHL", sphl = "SPHL",
  chl = "Canadian Hockey League", ncaa_mhockey = "Men's college hockey",
  ncaa_whockey = "Women's college hockey"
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

![A grid of hockey team logos, one row for each of eight leagues: the
PWHL, the PHF, the AHL, the ECHL, the SPHL, the Canadian Hockey League,
and men's and women's college hockey, eight teams in
each.](minor-hockey-viz_files/figure-html/logo-wall-1.png)

## Load the seasons

``` r

clean <- \(team) sub("^[a-z]+ - ", "", team) # "x - " marks a clinched place

pwhl <- fastRhockey::pwhl_standings(season = 2026) |>
  transmute(team = clean(team), across(c(games = games_played, points, goals_for, goals_against), as.integer))

# 2020 stopped in March and 2021 was short, so both are left out
ahl <- bind_rows(lapply(c(2010:2019, 2022:2026), \(season) {
  fastRhockey::ahl_standings(season = season) |>
    transmute(
      season = season, team = clean(team), games = as.integer(games_played), points = as.integer(points),
      goals_for = as.integer(goals_for), goals_against = as.integer(goals_against)
    )
}))
```

These calls are read from a snapshot taken on December 26, 2026
(fastRhockey 1.1.0), because the leagues’ data service is not called
when this site is built. `data-raw/article_fixtures.R` takes it with the
same code.

The tables name the teams, and the default `id_system = "auto"` reads
names:

``` r

ahl_now <- filter(ahl, season == 2026)
c(
  pwhl = !anyNA(sdv_resolve(pwhl$team, "pwhl")),
  ahl = !anyNA(sdv_resolve(ahl_now$team, "ahl"))
)
#> pwhl  ahl 
#> TRUE TRUE
```

## 2. The PWHL’s table

A win in regulation is worth three points, a win in overtime or a
shootout two, and a loss there one. Bars in each team’s color, with its
logo at the end:

``` r

pwhl |>
  mutate(team = reorder(team, points + (goals_for - goals_against) / 1000)) |>
  ggplot(aes(points, team)) +
  geom_col(aes(fill = team), width = 0.72) +
  geom_sdv_logos(aes(x = points + 2.6, team = team), league = "pwhl", height = 0.1) +
  geom_text(aes(x = 1, label = points), colour = "white", hjust = 0, fontface = "bold") +
  scale_fill_sdv(league = "pwhl") +
  scale_x_continuous(expand = expansion(mult = c(0, 0.06))) +
  labs(
    title = "PWHL points, 2025-26", subtitle = "Regular season, 30 games", x = "Points", y = NULL,
    caption = "Data: HockeyTech via fastRhockey | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )
```

![Horizontal bars of the eight PWHL teams' 2025-26 points, most at the
top, each in its team's color with the team logo at the
end.](minor-hockey-viz_files/figure-html/pwhl-points-1.png)

## 3. The AHL: goals for and against

All 32 teams, with the league averages from
[`geom_mean_lines()`](https://mrcaseb.github.io/ggpath/reference/geom_lines.html).
The y axis is reversed, so the best teams sit top right.

``` r

ahl_now |>
  mutate(gf = goals_for / games, ga = goals_against / games) |>
  ggplot(aes(gf, ga)) +
  geom_mean_lines(aes(x0 = gf, y0 = ga), colour = "grey50", linetype = "dashed") +
  geom_sdv_logos(aes(team = team), league = "ahl", width = 0.055) +
  scale_y_reverse() +
  labs(
    title = "AHL goals for and against, 2025-26",
    subtitle = "Goals per game, 72-game regular season; better defense is higher",
    x = "Goals scored per game", y = "Goals allowed per game",
    caption = "Data: HockeyTech via fastRhockey | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"))
```

![Scatter plot of the 32 AHL teams' 2025-26 goals scored per game
against goals allowed per game, each team drawn as its logo, with dashed
lines at the league averages and the goals-allowed axis
reversed.](minor-hockey-viz_files/figure-html/ahl-goals-1.png)

## 4. College hockey so far

ESPN’s team ids are the index’s for college hockey. Its standings always
hold the season being played, so this is 2026-27 through December 26,
2026:

``` r

standings <- function(path) {
  page <- jsonlite::fromJSON(
    paste0("https://site.api.espn.com/apis/v2/sports/hockey/", path, "/standings"),
    simplifyVector = FALSE
  )
  groups <- if (length(page$children)) page$children else list(page)
  entries <- do.call(c, lapply(groups, \(group) group$standings$entries))
  bind_rows(lapply(entries, \(entry) {
    # "wins-losses-ties": the men's `ties` column is empty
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
```

``` r

college_names <- c(ncaa_mhockey = "Men", ncaa_whockey = "Women")
top <- college |>
  mutate(games = wins + losses + ties, pct = (wins + ties / 2) / games) |>
  filter(games >= 10) |>
  arrange(desc(pct), desc(wins)) |>
  slice_head(n = 12, by = league) |>
  mutate(place = row_number(), .by = league) |>
  mutate(
    label = college_names[league],
    name = sprintf("%s (%d-%d-%d)", team, wins, losses, ties)
  )

ggplot(top, aes(pct, -place)) +
  geom_col(orientation = "y", fill = "#dbe4f0", width = 0.78) +
  geom_text(aes(x = 0.015, label = name), hjust = 0, size = 3.3) +
  lapply(names(college_names), \(key) {
    geom_sdv_logos(aes(x = pct + 0.055, team = team_id), data = filter(top, league == key), league = key, id_system = "team_id", height = 0.06)
  }) +
  facet_wrap(~label) +
  scale_x_continuous(labels = scales::label_percent(), limits = c(0, 1.12), breaks = seq(0, 1, 0.25)) +
  scale_y_continuous(breaks = NULL) +
  labs(
    title = "The best records in college hockey so far, 2026-27",
    subtitle = "Winning percentage, a tie counted as half a win, teams with ten games or more",
    x = NULL, y = NULL, caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    strip.text = element_text(face = "bold"), plot.title = element_text(face = "bold")
  )
```

![Two panels of horizontal bars, the twelve best winning percentages so
far in men's and in women's college hockey in 2026-27, each bar with its
team's logo at the
end.](minor-hockey-viz_files/figure-html/college-top-1.png)

## 5. Recipe: how much of an AHL season carries over?

**The brief:** your AHL team just finished near the top. The ticket
office wants to price next season’s packages as if it will do it again.
An AHL roster turns over every summer, as the NHL club above it calls
players up and trades others. How much of a good season is still there a
year later?

**The data:** 459 team-seasons from 2009-10 to 2025-26, without 2019-20
and 2020-21. Each team’s share of the points it could have won, next to
the same team’s share the season after. A team that moved or changed its
name drops out for that pair.

**The test:** sort the pairs into quarters by the first season and look
at the second. Then ask whether a straight line from last season
forecasts better than calling every team average, on seasons the line
hasn’t seen.

``` r

shares <- transmute(ahl, season, team, share = points / (2 * games))
pairs <- inner_join(
  shares, transmute(shares, season = season - 1, team, later = share),
  by = c("season", "team")
)
quarters <- pairs |>
  mutate(quarter = ntile(share, 4)) |>
  summarise(teams = n(), first = mean(share), second = mean(later), .by = quarter) |>
  arrange(desc(quarter))

line <- lm(later ~ share, pairs)
# leave one season out at a time
miss <- function(formula) {
  sqrt(mean(unlist(lapply(unique(pairs$season), \(held_out) {
    # the pairs on either side share a season with the held-out one, so leave them out too
    fit <- lm(formula, filter(pairs, abs(season - held_out) > 1))
    test <- filter(pairs, season == held_out)
    (predict(fit, test) - test$later)^2
  }))))
}
errors <- c(everyone_average = miss(later ~ 1), last_season = miss(later ~ share))
```

``` r

latest <- filter(pairs, season == 2025)
ggplot(pairs, aes(share, later)) +
  geom_abline(slope = 1, intercept = 0, colour = "grey60", linetype = "dashed") +
  geom_point(data = filter(pairs, season != 2025), colour = "grey78", size = 1.6) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = "#d1495b", linewidth = 1.1) +
  geom_sdv_logos(aes(team = team), data = latest, league = "ahl", width = 0.045) +
  scale_x_continuous(labels = scales::label_percent()) +
  scale_y_continuous(labels = scales::label_percent()) +
  labs(
    title = "A good AHL season mostly fades",
    subtitle = "Share of possible points. Logos: 2024-25 to 2025-26; dots: earlier pairs. Dashed: no change. Red: the fit.",
    x = "This season", y = "The season after",
    caption = "Data: HockeyTech via fastRhockey | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"))
```

![Scatter plot of AHL teams' share of points in one season against the
next, with a dashed line where nothing changes and a much flatter fitted
line. The 2024-25 to 2025-26 pairs are drawn as team logos over grey
dots for the earlier
seasons.](minor-hockey-viz_files/figure-html/carry-over-chart-1.png)

``` r

quarters |>
  mutate(quarter = c("Best quarter", "Second", "Third", "Worst quarter")) |>
  gt() |>
  cols_label(quarter = "", teams = "Pairs", first = "This season", second = "The season after") |>
  fmt_percent(c(first, second), decimals = 1) |>
  tab_header(
    title = "Share of possible points, one season to the next",
    subtitle = "AHL teams, sorted by the first season"
  ) |>
  tab_source_note("Data: HockeyTech via fastRhockey | Table: sdvplotR") |>
  gt_theme_sdv()
```

| Share of possible points, one season to the next |  |  |  |
|----|----|----|----|
| AHL teams, sorted by the first season |  |  |  |
|  | Pairs | This season | The season after |
| Best quarter | 93 | 65.8% | 59.2% |
| Second | 93 | 58.8% | 56.5% |
| Third | 94 | 53.3% | 56.4% |
| Worst quarter | 94 | 44.9% | 51.3% |
| Data: HockeyTech via fastRhockey \| Table: sdvplotR |  |  |  |

**The answer:** price in about a third of it. A point of difference this
season is worth 0.35 next season. The best quarter of teams won 66% of
their points and then 59%; the worst quarter went from 45% to 51%.

**Before you rely on it:** as a forecast it’s weak. Knowing last season
cuts the typical miss only from 8.2 to 7.7 points of share. The average
team wins more than half of its possible points, because a game that
goes past regulation hands out three points instead of two. And the
pairs treat a team as the same one even when its NHL partner changed.

## Related articles

- [NHL
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/nhl-viz.md)
- [Junior Hockey
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/junior-hockey-viz.md)
- [European Hockey
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/euro-hockey-viz.md)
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
