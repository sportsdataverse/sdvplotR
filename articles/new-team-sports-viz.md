# Lacrosse, Footy, Rugby and Volleyball Visualizations

On this page

sdvplotR now has the teams of 14 more leagues: pro and college lacrosse,
Australian football, rugby league and rugby union, college volleyball,
field hockey and water polo, and the two indoor golf leagues. This page
draws:

- a logo wall of all fourteen;
- the National Lacrosse League table;
- the AFL ladder and its tiebreak;
- where the best women’s college volleyball teams won their matches;
- a team’s logo on a lacrosse field;
- what home ground is worth in the AFL and NRL, and when it’s worth
  nothing.

``` r

library(sdvplotR)
library(ggplot2)
library(dplyr)
library(gt)
```

## 1. Fourteen leagues at a glance

These leagues use ESPN’s team ids, so an id from any ESPN page works
with `id_system = "team_id"`. Up to ten teams from each:

``` r

new_leagues <- c(
  pll = "Premier Lacrosse League", nll = "National Lacrosse League",
  ncaa_mlacrosse = "Men's college lacrosse", ncaa_wlacrosse = "Women's college lacrosse",
  afl = "Australian Football League", nrl = "National Rugby League", rugby = "Rugby union",
  ncaa_mvolleyball = "Men's college volleyball", ncaa_wvolleyball = "Women's college volleyball",
  ncaa_fieldhockey = "College field hockey",
  ncaa_mwaterpolo = "Men's college water polo", ncaa_wwaterpolo = "Women's college water polo",
  tgl = "TGL", wtgl = "WTGL"
)
wall <- lapply(names(new_leagues), \(league) {
  teams <- arrange(sdv_teams(league), name)
  label <- sprintf("%s\n%d teams", new_leagues[[league]], nrow(teams))
  tibble(league, label, team_id = head(teams$team_id, 10)) |> mutate(x = row_number())
}) |>
  bind_rows()

ggplot(wall, aes(x, label)) +
  # one layer per league: a geom takes one `league`
  lapply(names(new_leagues), \(key) {
    geom_sdv_logos(
      aes(team = team_id),
      data = filter(wall, league == key), league = key, id_system = "team_id", height = 0.045
    )
  }) +
  scale_x_continuous(limits = c(0.5, 10.5)) +
  scale_y_discrete(limits = rev(unique(wall$label))) +
  labs(title = "Fourteen leagues new to sdvplotR", x = NULL, y = NULL, caption = "Viz: sdvplotR") +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), axis.text.x = element_blank(), plot.title = element_text(face = "bold"))
```

![A grid of team logos, one row for each of 14 leagues new to sdvplotR,
from the Premier Lacrosse League to WTGL, up to ten teams in
each.](new-team-sports-viz_files/figure-html/logo-wall-1.png)

## Load the season

ESPN’s public JSON has all of these sports. Standings give a row per
team, and the AFL’s scoreboard a row per game:

``` r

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
```

These calls are read from a snapshot taken on December 23, 2026, because
the site does not call ESPN’s data service when it is built.
`data-raw/article_fixtures.R` takes it with the same code.

## 2. The NLL table

``` r

nll |>
  arrange(desc(winPercent), desc(pointDifferential)) |>
  select(logo = team_id, team, wins, losses, winPercent, pointsFor, pointsAgainst, pointDifferential) |>
  gt() |>
  gt_sdv_logos(columns = logo, league = "nll", id_system = "team_id", height = 26) |>
  fmt_number(winPercent, decimals = 3) |>
  fmt_number(pointDifferential, decimals = 0, force_sign = TRUE) |>
  cols_label(
    logo = "", team = "Team", wins = "W", losses = "L", winPercent = "PCT",
    pointsFor = "GF", pointsAgainst = "GA", pointDifferential = "DIFF"
  ) |>
  tab_header(title = "NLL standings, 2025-26", subtitle = "Regular season") |>
  tab_source_note("Data: ESPN | Viz: sdvplotR") |>
  gt_theme_athletic()
```

| NLL standings, 2025-26 |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Regular season |  |  |  |  |  |  |  |
|  | Team | W | L | PCT | GF | GA | DIFF |
| ![Vancouver Warriors](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/ab/ab8c15fe046892ce626aa1408b4415d47ec81477fbd16b2f12160b6920488153.png) | Vancouver Warriors | 13 | 5 | 0.722 | 200 | 170 | +30 |
| ![Georgia Swarm](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/47/4730da1ae7edb07d6d843d7883b6aef9202b8a101ca673568ba773a786c9fe89.png) | Georgia Swarm | 12 | 6 | 0.667 | 193 | 156 | +37 |
| ![Saskatchewan Rush](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/14/14d79048d0c2b273d7c9369e215ebbf2280d11b4777f13b061298ea29a4c3733.png) | Saskatchewan Rush | 12 | 6 | 0.667 | 206 | 176 | +30 |
| ![Colorado Mammoth](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/05/05eb3568a002236163a2e641d6710574c27375af5757b0a571467ba918559e26.png) | Colorado Mammoth | 12 | 6 | 0.667 | 206 | 179 | +27 |
| ![Buffalo Bandits](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d1/d1b3f6a041dfe6e07a6f35ed83b05e353667ec375357e94d4657432188379d19.png) | Buffalo Bandits | 11 | 7 | 0.611 | 199 | 183 | +16 |
| ![Toronto Rock](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/87/875847845fa481d6bcadc20d7cae9fc0d90cf0bb3897e490d7298cf1574edda7.png) | Toronto Rock | 11 | 7 | 0.611 | 195 | 186 | +9 |
| ![Halifax Thunderbirds](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/12/12989799a916706a37a8fdae45cd28bc6c39cac5cc704bbd1a3c149b707c8625.png) | Halifax Thunderbirds | 8 | 10 | 0.444 | 187 | 182 | +5 |
| ![San Diego Seals](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/45/4532157bc75518677eaa4ef480371b3bf8a9cac9c67701f80eac96c579304a0d.png) | San Diego Seals | 8 | 10 | 0.444 | 185 | 191 | −6 |
| ![Las Vegas Desert Dogs](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/f5/f5a446a5081c6d278103d0e2732cde59658c32c213f9ee67d3f197bb9f95893a.png) | Las Vegas Desert Dogs | 8 | 10 | 0.444 | 219 | 229 | −10 |
| ![Ottawa Black Bears](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d2/d22d0923c1c21883de0f5c18f7fc40d0cdd23268a2b30966f760288144a1fa73.png) | Ottawa Black Bears | 8 | 10 | 0.444 | 185 | 203 | −18 |
| ![Calgary Roughnecks](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/07/07b277022f830a3f675934b4e59757fd5852d61fba75d3b0dc02825d58792196.png) | Calgary Roughnecks | 6 | 12 | 0.333 | 187 | 205 | −18 |
| ![Oshawa FireWolves](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/97/97c3929461eb70615a36b33ea5928944988419f06ccc7d3be01c96a219f49270.png) | Oshawa FireWolves | 6 | 12 | 0.333 | 179 | 212 | −33 |
| ![Rochester Knighthawks](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/a0/a0902ce1b6b8c1eb0d425c4a45b1e3b8bbbba7bc031f2cac8fa6a4c8c01f2f8c.png) | Rochester Knighthawks | 6 | 12 | 0.333 | 205 | 239 | −34 |
| ![Philadelphia Wings](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/e9/e998672b0b5c79da73a98a7008ce92323b0abe9372f58434fd51463ace479b3c.png) | Philadelphia Wings | 5 | 13 | 0.278 | 165 | 200 | −35 |
| Data: ESPN \| Viz: sdvplotR |  |  |  |  |  |  |  |

## 3. The AFL ladder’s tiebreak

Teams level on points in Australian football are split by percentage:
points scored for every 100 allowed. The bars are in club colors and
start at 100, where a team scores as much as it concedes.

``` r

ggplot(ladder, aes(percentage - 100, rank)) +
  geom_col(aes(fill = team), orientation = "y", width = 0.7, show.legend = FALSE) +
  geom_vline(xintercept = 0, linewidth = 0.4) +
  geom_sdv_logos(
    aes(x = percentage - 100 + ifelse(percentage >= 100, 4, -4), team = team_id),
    league = "afl", id_system = "team_id", height = 0.05
  ) +
  scale_fill_sdv(league = "afl") +
  scale_x_continuous(labels = \(x) x + 100, breaks = seq(-40, 40, 10), limits = c(-44, 44)) +
  scale_y_reverse(breaks = 1:18) +
  labs(
    title = "AFL ladder and percentage, 2026",
    x = "Percentage (points scored per 100 allowed)", y = "Place on the ladder",
    caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )
```

![Horizontal bars of each AFL club's 2026 percentage in club colors,
starting at 100 and running down the ladder from first to eighteenth,
with the club's logo at the end of its
bar.](new-team-sports-viz_files/figure-html/afl-ladder-1.png)

## 4. Where volleyball’s best teams won

The 12 best records in Division I women’s volleyball going into the NCAA
tournament, split by where the wins came.

``` r

best <- volleyball |>
  arrange(desc(wins / (wins + losses)), desc(wins)) |>
  head(12) |>
  mutate(place = row_number())
wins <- bind_rows(
  transmute(best, place, where = "Home", won = homeWins),
  transmute(best, place, where = "Away", won = roadWins),
  transmute(best, place, where = "Neutral", won = neutralWins)
) |>
  mutate(where = factor(where, levels = c("Neutral", "Away", "Home")))

ggplot(wins, aes(place, won)) +
  geom_col(aes(fill = where), width = 0.75) +
  geom_sdv_logos(
    aes(y = wins + 2.2, team = team_id),
    data = best, league = "ncaa_wvolleyball", id_system = "team_id", height = 0.1
  ) +
  scale_fill_manual(
    values = c(Home = "#1b4965", Away = "#5fa8d3", Neutral = "#cae9ff"),
    breaks = c("Home", "Away", "Neutral")
  ) +
  scale_x_continuous(breaks = best$place, labels = paste0(best$wins, "-", best$losses)) +
  scale_y_continuous(limits = c(0, 36), expand = c(0, 0)) +
  labs(
    title = "The best records before the NCAA tournament, women's volleyball 2026",
    x = NULL, y = "Matches won", fill = NULL, caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom", panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(), plot.title = element_text(face = "bold")
  )
```

![Stacked bars of home, away and neutral wins for the 12 best Division I
women's volleyball records of 2026, in order, each topped by the
school's logo. Nebraska is first at
31-0.](new-team-sports-viz_files/figure-html/volleyball-wins-1.png)

## 5. A team’s logo on a lacrosse field

The PLL, the NLL and both college lacrosse leagues also have a playing
surface. The grass stays green, as it does for soccer and baseball, and
`center_logo = TRUE` puts the team’s logo at midfield.

``` r

sdv_surface("pll", "New York Atlas", center_logo = TRUE)
sdv_surface("ncaa_mlacrosse", "Notre Dame", center_logo = TRUE)
```

![The New York Atlas's PLL field with the team's logo at
midfield.](new-team-sports-viz_files/figure-html/lacrosse-fields-1.png)![Notre
Dame's college lacrosse field with the school's logo at
midfield.](new-team-sports-viz_files/figure-html/lacrosse-fields-2.png)

## 6. Recipe: what is home ground worth?

**The brief:** you run the office tipping competition. Everyone gives
the home team a few points, every week, in every game. But Melbourne’s
clubs share two grounds, so in nearly a third of the Victorian clubs’
home games the “visitors” are at home too. When should you count home
ground, and for how much?

**The data:** regular-season games at the home club’s own ground, 1,488
from the AFL since 2017 and 1,739 from the NRL since 2015, without 2020
and 2021, when the pandemic moved clubs away from home. A ground counts
as a club’s own if it hosted three or more games there that season. That
makes three kinds of game: the visitors share the ground, they are local
but have their own, or they traveled. The numbers below come from the
Python version of this recipe, [Lacrosse, Australian football, rugby &
college volleyball in
sdvplot](https://sdvplot.sportsdataverse.org/docs/tutorials/leagues/new-team-sports#recipe-what-is-home-ground-worth),
which downloads those seasons, takes out how good each club was, and
shows every step.

``` r

kinds <- c("ground is shared", "visitors are local", "visitors traveled")
worth <- tibble(
  league = rep(c("AFL", "NRL"), each = 3),
  kind = factor(rep(kinds, 2), levels = rev(kinds)),
  games = c(273, 231, 984, 70, 451, 1218),
  points = c(-1.3, 7.4, 8.1, 1.0, 4.0, 2.5),
  give_or_take = c(3.9, 4.3, 2.0, 4.0, 1.6, 1.0) # two standard errors
)
stopifnot(sum(worth$games[worth$league == "AFL"]) == 1488, sum(worth$games[worth$league == "NRL"]) == 1739)
```

**The chart:** if the trip mattered, the bottom row would sit well to
the right of the middle one. It doesn’t in either league. In the AFL the
row that stands apart is the top one, where the visitors know the ground
as well as the home side. NRL margins are about half the size of AFL
ones, so compare rows, not panels.

``` r

marks <- tibble(league = c("AFL", "NRL"), x = c(-4, -2.4))

ggplot(worth, aes(points, kind)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey60") +
  geom_pointrange(
    aes(xmin = points - give_or_take, xmax = points + give_or_take, colour = league),
    linewidth = 1.1, size = 0.8
  ) +
  geom_text(aes(label = sprintf("%+.1f", points)), vjust = -1.2, colour = "grey15") +
  # a league's own mark: the league's name is its team
  geom_sdv_logos(aes(x = x, y = 1.6, team = league), data = marks[1, ], league = "afl", height = 0.2) +
  geom_sdv_logos(aes(x = x, y = 1.6, team = league), data = marks[2, ], league = "nrl", height = 0.2) +
  facet_wrap(~league, scales = "free_x") +
  scale_colour_manual(values = c(AFL = "#0a4c92", NRL = "#1a7f37"), guide = "none") +
  labs(
    title = "Visitors from down the road do no better than those who traveled",
    x = "Points home ground was worth", y = NULL, caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), plot.title = element_text(face = "bold"))
```

![Points home ground was worth, with ranges. AFL: minus 1.3 when the
ground is shared, 7.4 when the visitors are local, 8.1 when they
traveled. NRL: 1.0, 4.0 and
2.5.](new-team-sports-viz_files/figure-html/worth-chart-1.png)

**The test:** the AFL pattern repeats in seasons it hadn’t seen. Fitted
up to 2024, home ground was worth -2.1, 7.0 and 8.0 points in the three
kinds of game; in 2025 and 2026 on their own it was 1.0, 8.6 and 8.4.

**Who really plays at home?** Every AFL club was the home side 11 or 12
times in 2026. Count the games on its own ground, split by whether the
visitors call it home too. Games moved elsewhere are left out.

``` r

own <- count(afl_games, ground, club = home) |> filter(n >= 3)
real_home <- afl_games |>
  semi_join(own, by = c("ground", home = "club")) |>
  left_join(mutate(own, shared = TRUE), by = c("ground", away = "club")) |>
  group_by(club = home) |>
  summarise(real = sum(is.na(shared)), shared = sum(!is.na(shared))) |>
  arrange(desc(real), club) |>
  mutate(place = row_number())

ggplot(real_home, aes(place)) +
  geom_col(aes(y = real + shared, fill = "z"), width = 0.75) +
  geom_col(aes(y = real, fill = club), width = 0.75) +
  geom_sdv_logos(aes(y = real + shared + 1, team = club), league = "afl", height = 0.11) +
  scale_fill_manual(
    values = c(setNames(sdv_team_colors("afl", real_home$club), real_home$club), z = "grey88"),
    breaks = "z", labels = "shared with the visitors"
  ) +
  scale_y_continuous(limits = c(0, 14), breaks = seq(0, 12, 3), expand = c(0, 0)) +
  labs(
    title = "Not every home game is one: AFL, 2026", x = NULL, y = "Games on the club's own ground",
    fill = NULL, caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom", axis.text.x = element_blank(), panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(), plot.title = element_text(face = "bold")
  )
```

![Stacked bars of each AFL club's 2026 home games on its own ground, in
club color, with those against a club that shares the ground in grey.
Adelaide, Brisbane, GWS, Port Adelaide and Sydney had 11 games to
themselves; Carlton and Collingwood
five.](new-team-sports-viz_files/figure-html/real-home-1.png)

**The answer:** in the AFL, home ground is worth about 8 points, and
about nothing when the visitors share the ground. How far the visitors
came makes no difference you can see. So give the home side its points
at Fremantle and Brisbane, and hold them back when Carlton hosts
Collingwood at the MCG. In the NRL a home game is worth 2 to 4 points
when the visitors don’t share the ground, and distance doesn’t add to it
there either.

Don’t expect it to win the competition. Counting home ground at all was
worth 15 more correct tips out of 372 in 2025 and 2026. Knowing which
grounds are shared added two more, which is luck-sized.

**Before you rely on it:** the ranges are wide. In the AFL the gap
between shared grounds and the rest is clear of chance, but the gap
between local and traveling visitors isn’t: read it as “no sign of a
travel effect”, not “travel costs nothing”. The NRL has only 70
shared-ground games, too few to say whether its shared grounds work the
same way. A shared ground also means a split crowd, and these numbers
can’t tell knowing the ground from having the fans. Nearly nine in ten
of the AFL’s shared-ground games were at the MCG or Marvel Stadium, so
this is mostly a finding about Melbourne.

## Related articles

- [Leagues and
  Identifiers](https://sdvplotR.sportsdataverse.org/articles/leagues-and-identifiers.md)
- [Surfaces and Shot
  Charts](https://sdvplotR.sportsdataverse.org/articles/cookbook-surfaces-shot-charts.md)
- [Golf, Tennis, UFC and
  NASCAR](https://sdvplotR.sportsdataverse.org/articles/individual-sports-viz.md)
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
