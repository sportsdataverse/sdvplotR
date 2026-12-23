# CFL Visualizations

On this page

Canada’s nine teams, drawn from the two seasons ESPN has: 2021 and 2022.
ESPN’s CFL pages stop there, so treat this as a way to work with the
league’s logos, colors and field, and not as this season’s table. This
page draws:

- the nine logos on a CFL field;
- the 2022 standings;
- how each team changed from 2021 to 2022;
- a CFL field next to an NFL one;
- whether a CFL lead is less safe than the same lead in the NFL.

``` r

library(sdvplotR)
library(ggplot2)
library(dplyr)
library(gt)
```

## 1. Nine teams on their own field

A CFL field is 110 yards by 65, with end zones 20 yards deep.
`sdv_surface("cfl")` draws it with
[sportyR](https://sportyR.sportsdataverse.org), and the logos go on like
points, in the field’s own yards with midfield at zero.

``` r

teams <- tribble(
  ~team_id, ~team, ~division, ~x, ~y,
  "79", "BC Lions", "West", -44, 15,
  "80", "Calgary Stampeders", "West", -44, -15,
  "81", "Edmonton Elks", "West", -27, 0,
  "84", "Saskatchewan Roughriders", "West", -12, 15,
  "86", "Winnipeg Blue Bombers", "West", -12, -15,
  "82", "Hamilton Tiger-Cats", "East", 12, 15,
  "83", "Montreal Alouettes", "East", 12, -15,
  "87", "Ottawa Redblacks", "East", 40, 15,
  "85", "Toronto Argonauts", "East", 40, -15
)

sdv_surface("cfl") +
  geom_sdv_logos(aes(x, y, team = team_id), data = teams, league = "cfl", id_system = "team_id", height = 0.2) +
  labs(title = "The CFL's West (left) and East (right)", caption = "Viz: sdvplotR")
```

![The nine CFL teams' logos on a Canadian football field, the five West
teams on the left half and the four East teams on the
right.](cfl-viz_files/figure-html/field-1.png)

## Load the games

One request brings a whole season from ESPN’s public JSON. The recipe
needs the NFL too, so the same function reads both leagues.

``` r

# one row per finished game, with the score after three quarters
scoreboard <- function(league, year) {
  page <- jsonlite::fromJSON(
    paste0("https://site.api.espn.com/apis/site/v2/sports/football/", league, "/scoreboard?limit=1000&dates=", year),
    simplifyVector = FALSE
  )
  lapply(Filter(\(event) event$status$type$completed, page$events), \(event) {
    teams <- event$competitions[[1]]$competitors
    host <- Find(\(team) team$homeAway == "home", teams)
    guest <- Find(\(team) team$homeAway == "away", teams)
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
  filter(stage == "regular-season", season %in% 2015:2025)
```

These calls are read from a snapshot taken on December 23, 2026, because
the site does not call ESPN’s data service when it is built.
`data-raw/article_fixtures.R` takes it with the same code.

## 2. The 2022 standings, from the games

A win is worth two points and a tie one, and each row’s games add up to
the table. BC and Calgary finished level, and BC is second because it
won two of their three games:

``` r

regular <- filter(cfl, stage == "regular-season")
sides <- bind_rows(
  transmute(regular, season, team_id = home_id, rival = away_id, scored = home_score, allowed = away_score),
  transmute(regular, season, team_id = away_id, rival = home_id, scored = away_score, allowed = home_score)
)
standings <- sides |>
  summarise(
    gp = n(), w = sum(scored > allowed), l = sum(scored < allowed), pf = sum(scored), pa = sum(allowed),
    .by = c(season, team_id)
  ) |>
  mutate(points = 2 * w + (gp - w - l), diff = pf - pa) |>
  left_join(select(teams, team_id, team, division), by = "team_id")
# teams level on points are ranked by the games between them, then by point difference
level <- select(standings, season, division, points, team_id)
between <- sides |>
  inner_join(level, by = c("season", "team_id")) |>
  inner_join(rename(level, rival = team_id), by = c("season", "division", "points", "rival")) |>
  summarise(between = mean(scored > allowed), .by = c(season, team_id))
standings <- standings |>
  left_join(between, by = c("season", "team_id")) |>
  arrange(desc(division), desc(points), desc(between), desc(diff))

standings |>
  filter(season == 2022) |>
  select(division, team_id, team, gp, w, l, points, pf, pa, diff) |>
  gt(groupname_col = "division") |>
  gt_sdv_logos(columns = team_id, league = "cfl", id_system = "team_id", height = 28) |>
  fmt_number(diff, decimals = 0, force_sign = TRUE) |>
  cols_label(
    team_id = "", team = "Team", gp = "GP", w = "W", l = "L", points = "PTS", pf = "PF", pa = "PA", diff = "DIFF"
  ) |>
  tab_header(title = "CFL standings, 2022", subtitle = "Regular season") |>
  tab_source_note("Data: ESPN | Viz: sdvplotR") |>
  gt_theme_athletic()
```

| CFL standings, 2022 |  |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|----|
| Regular season |  |  |  |  |  |  |  |  |
|  | Team | GP | W | L | PTS | PF | PA | DIFF |
| West |  |  |  |  |  |  |  |  |
| ![Winnipeg Blue Bombers](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d3/d3bd685ab896855f3364344a5ae48788fee145a97c8873cd3c0b1a5c1d8739cf.svg) | Winnipeg Blue Bombers | 18 | 15 | 3 | 30 | 538 | 370 | +168 |
| ![BC Lions](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/c1/c120fd8d817091c51d46bb09b8ae8a4a1f4a6abacee6772c23cd025083de2f5b.svg) | BC Lions | 18 | 12 | 6 | 24 | 525 | 405 | +120 |
| ![Calgary Stampeders](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d9/d922dadd2f722cee1d0344c691d31ab291808edae2ba9a1bee55097ec43831be.svg) | Calgary Stampeders | 18 | 12 | 6 | 24 | 562 | 397 | +165 |
| ![Saskatchewan Roughriders](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/bf/bfd28ed3b237263dbf1f7fd1199ea847d995d5b9fb3387adbf25d0a75d71fe46.svg) | Saskatchewan Roughriders | 18 | 6 | 12 | 12 | 387 | 476 | −89 |
| ![Edmonton Elks](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/6d/6d826270fd26e509cdcc2893d7f0571aadb656db432b54384eac5fd9ca70a774.svg) | Edmonton Elks | 18 | 4 | 14 | 8 | 354 | 599 | −245 |
| East |  |  |  |  |  |  |  |  |
| ![Toronto Argonauts](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/8a/8a931ef8a50905f7576b90bfa65e8cef5c08d12c47cec7053a55d5aa3b8b2fdd.svg) | Toronto Argonauts | 18 | 11 | 7 | 22 | 443 | 425 | +18 |
| ![Montreal Alouettes](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/38/38d21465145c01900198229be3b635c66933b4a565f09967fa6e7a5c7868a838.svg) | Montreal Alouettes | 18 | 9 | 9 | 18 | 476 | 466 | +10 |
| ![Hamilton Tiger-Cats](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d9/d9cc9afeedb3a0a99bbacbb75afec640696acfcc0c0590dbd6ccc4a2914bdf55.svg) | Hamilton Tiger-Cats | 18 | 8 | 10 | 16 | 421 | 473 | −52 |
| ![Ottawa Red Blacks](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/88/88124fce713635147abf1a93792aefe80b01e1a5aa0cb05673248e039d6642f5.svg) | Ottawa Redblacks | 18 | 4 | 14 | 8 | 380 | 475 | −95 |
| Data: ESPN \| Viz: sdvplotR |  |  |  |  |  |  |  |  |

## 3. How each team changed in a year

Points scored and allowed a game, with a line from 2021 (faded) to 2022.
Up and to the right is better.

``` r

rates <- mutate(standings, scored = pf / gp, allowed = pa / gp)

ggplot(rates, aes(scored, allowed)) +
  geom_abline(slope = -1, linetype = "dashed", colour = "grey70") + # equal, on a reversed axis
  geom_line(aes(colour = team), linewidth = 1.1, alpha = 0.6, show.legend = FALSE) +
  geom_sdv_logos(
    aes(team = team_id),
    data = filter(rates, season == 2021), league = "cfl", id_system = "team_id", height = 0.055, alpha = 0.35
  ) +
  geom_sdv_logos(
    aes(team = team_id),
    data = filter(rates, season == 2022), league = "cfl", id_system = "team_id", height = 0.085
  ) +
  scale_colour_sdv(league = "cfl") +
  scale_x_continuous(expand = expansion(mult = 0.1)) +
  scale_y_reverse(expand = expansion(mult = 0.1)) +
  labs(
    title = "CFL teams from 2021 (faded) to 2022", x = "Points scored a game", y = "Points allowed a game",
    caption = "Dashed: scored as many as allowed. Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"))
```

![Points scored against points allowed per game for each CFL team, with
a line in team color from its faded 2021 logo to its 2022
logo.](cfl-viz_files/figure-html/change-1.png)

## 4. A CFL field next to an NFL one

Give
[`sdv_surface()`](https://sdvplotR.sportsdataverse.org/reference/sdv_surface.md)
a team and the end zones take its color. `center_logo = TRUE` puts the
logo at midfield. The Canadian field is 30 yards longer from back line
to back line and nearly 12 yards wider.

``` r

sdv_surface("cfl", "Winnipeg Blue Bombers", center_logo = TRUE)
sdv_surface("nfl", "GB", center_logo = TRUE)
```

![Winnipeg's CFL field in the team's colors with its logo at
midfield.](cfl-viz_files/figure-html/fields-1.png)![Green Bay's NFL
field in the team's colors with its logo at
midfield.](cfl-viz_files/figure-html/fields-2.png)

## 5. Recipe: is a CFL lead less safe than an NFL lead?

**The brief:** your team is up six after three quarters. In the CFL,
that’s when someone at the bar says “no lead is safe”. The league has
three downs instead of four, a clock that lets the trailing team get
more plays in the last three minutes, and a single point for kicks that
aren’t returned. Is a lead there really worth less than the same lead in
the NFL?

**The data:** the two CFL seasons, playoffs included, and eleven NFL
regular seasons to measure them against. A league with smaller leads
would lose more of them, so compare leads of the same size. The question
is who won, so the ten NFL games that ended tied are left out.

``` r

leads <- function(games) {
  games |>
    mutate(after_three = home_three - away_three, end = home_score - away_score) |>
    filter(!is.na(after_three), after_three != 0, end != 0) |>
    transmute(season, lead = abs(after_three), held = sign(after_three) == sign(end))
}
both <- bind_rows(CFL = leads(cfl), NFL = leads(nfl), .id = "league") |>
  mutate(size = cut(lead, c(0, 4, 8, 16, Inf), c("1 to 4", "5 to 8", "9 to 16", "17 or more")))
by_size <- both |>
  summarise(games = n(), held = sum(held), lead = mean(lead), .by = c(league, size)) |>
  mutate(share = held / games) |>
  arrange(size, league)
by_size |>
  select(-lead) |>
  mutate(share = round(100 * share))
#>   league       size games held share
#> 1    CFL     1 to 4    37   20    54
#> 2    NFL     1 to 4   683  432    63
#> 3    CFL     5 to 8    31   19    61
#> 4    NFL     5 to 8   601  480    80
#> 5    CFL    9 to 16    54   49    91
#> 6    NFL    9 to 16   818  745    91
#> 7    CFL 17 or more    24   24   100
#> 8    NFL 17 or more   622  613    99
```

CFL leaders won 112 of 146 and NFL leaders 2,270 of 2,724. The gap is
all in leads of one score.

**The test:** fit one curve to the NFL games, the chance that a lead of
any size holds. Then hand each CFL lead to that curve. If the leagues
were alike, how many of the CFL leaders should have won?

``` r

curve <- glm(held ~ 0 + lead, binomial, filter(both, league == "NFL"))
chance <- predict(curve, filter(both, league == "CFL"), type = "response")
c(expected = sum(chance), give_or_take = sqrt(sum(chance * (1 - chance))), won = sum(both$held[both$league == "CFL"]))
#>     expected give_or_take          won 
#>   120.134582     4.279581   112.000000
```

Eight wins short, where luck alone moves the count by about four either
way. That’s a hint and not proof: two leagues with the same odds would
show a gap this wide, in one direction or the other, about one time in
sixteen.

**The chart:** the curve is the NFL. The dots are the CFL, with a bar
for the range you’d expect from so few games.

``` r

nfl_curve <- tibble(lead = seq(1, 28, 0.25))
nfl_curve$share <- predict(curve, nfl_curve, type = "response")
cfl_leads <- filter(by_size, league == "CFL") |>
  # the 95% Wilson range, which behaves at 0% and 100%
  mutate(
    middle = (share + 1.92 / games) / (1 + 3.84 / games),
    half = 1.96 * sqrt(share * (1 - share) / games + 0.96 / games^2) / (1 + 3.84 / games)
  )
marks <- tibble(league = c("CFL", "NFL"), x = c(9, 28.7), y = c(0.47, 0.965))

ggplot(cfl_leads, aes(lead, share)) +
  geom_line(data = nfl_curve, colour = "#013369", linewidth = 1.3) +
  geom_linerange(aes(ymin = middle - half, ymax = middle + half), colour = "#c8102e", linewidth = 1.2, alpha = 0.5) +
  geom_point(colour = "#c8102e", size = 4) +
  geom_text(aes(label = sprintf("%s\n%d of %d", size, held, games)), hjust = -0.2, vjust = 1.3, size = 3.4) +
  # a league's own mark: the league's name is its team
  geom_sdv_logos(aes(x, y, team = league), data = marks[1, ], league = "cfl", height = 0.12) +
  geom_sdv_logos(aes(x, y, team = league), data = marks[2, ], league = "nfl", height = 0.12) +
  scale_x_continuous(limits = c(0, 30)) +
  scale_y_continuous(limits = c(0.3, 1.03), breaks = c(0.4, 0.6, 0.8, 1), labels = \(share) paste0(100 * share, "%")) +
  labs(
    title = "CFL leads (red) against the NFL's odds",
    x = "Points ahead after three quarters", y = "How often the lead held",
    caption = "CFL 2021 and 2022, NFL 2015 to 2025. Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"))
```

![The NFL's chance of holding a lead after three quarters as a curve by
size of lead, with four CFL points and their wide ranges. Leads of 1 to
4 held 20 times in 37 and 5 to 8 held 19 in 31, both under the curve.
Leads of 9 to 16 held 49 in 54 and 17 or more 24 in 24, on
it.](cfl-viz_files/figure-html/leads-1.png)

**The answer:** a big one isn’t, and a small one might be. CFL teams
nine or more points ahead after three quarters won 73 of 78, which is
what NFL teams would have done. Up by eight or less they won 39 of 68,
or 57%, where the NFL’s number is 71%. So the bar has half a point,
about one-score leads. For a forecast, though, the NFL’s curve did as
well in 2022 as one learned from the CFL’s 2021 games. The Python
version of this recipe, [The CFL in
sdvplot](https://sdvplot.sportsdataverse.org/docs/tutorials/leagues/cfl#recipe-is-a-cfl-lead-less-safe-than-an-nfl-lead),
has that check.

**Before you rely on it:** the one-score gap was found by looking at
four groups and picking out two, which makes gaps look bigger than they
are. It rests on 68 games from two seasons, and ESPN has no more CFL
seasons to check it on. And the count can’t say why: three downs, the
last three minutes and home crowds are all in there together.

## Related articles

- [NFL
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/nfl-viz.md)
- [Surfaces and Shot
  Charts](https://sdvplotR.sportsdataverse.org/articles/cookbook-surfaces-shot-charts.md)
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
