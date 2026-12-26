# Cricket and National Teams

On this page

Teams that play for a country, and the T20 leagues they come from:

- logos for cricket’s countries and clubs, and for national basketball
  and hockey teams;
- the 2026 men’s T20 World Cup, group by group;
- the Caribbean Premier League’s table;
- the Olympic basketball tournaments of 2024;
- a recipe: how many runs are enough in a T20?

All of it comes from ESPN’s public JSON, whose team ids are the index’s
for cricket, `"fiba"` and `"iihf"`.

``` r

library(sdvplotR)
library(ggplot2)
library(dplyr)
library(gt)
```

## 1. Countries and clubs

Cricket is one league in the index, `"cricket"`. It holds countries and
franchises, men’s and women’s, so pick the teams by id:

``` r

pick <- function(label, league, names) {
  teams <- sdv_teams(league)
  tibble(label, league, team_id = teams$team_id[match(names, teams$name)], x = seq_along(names))
}
wall <- bind_rows(
  pick("Cricket: countries", "cricket", c(
    "India", "Australia", "England", "Pakistan", "New Zealand", "South Africa", "Sri Lanka", "Bangladesh"
  )),
  pick("Cricket: Indian Premier League", "cricket", c(
    "Chennai Super Kings", "Mumbai Indians", "Kolkata Knight Riders", "Royal Challengers Bengaluru",
    "Rajasthan Royals", "Gujarat Titans", "Delhi Capitals", "Punjab Kings"
  )),
  pick("Cricket: Big Bash League", "cricket", c(
    "Adelaide Strikers", "Brisbane Heat", "Hobart Hurricanes", "Melbourne Renegades",
    "Melbourne Stars", "Perth Scorchers", "Sydney Sixers", "Sydney Thunder"
  )),
  pick("Basketball: fiba", "fiba", c(
    "United States", "France", "Serbia", "Germany", "Canada", "Australia", "Spain", "Japan"
  )),
  pick("Hockey: iihf", "iihf", c(
    "Canada", "United States", "Sweden", "Finland", "Switzerland", "Slovakia", "Denmark", "Latvia"
  ))
)
stopifnot(!anyNA(wall$team_id))

ggplot(wall, aes(x, label)) +
  # one layer per league: a geom takes one `league`
  lapply(unique(wall$league), \(key) {
    geom_sdv_logos(
      aes(team = team_id),
      data = filter(wall, league == key), league = key, id_system = "team_id", height = 0.13
    )
  }) +
  scale_x_continuous(expand = expansion(add = 0.6)) +
  scale_y_discrete(limits = rev(unique(wall$label))) +
  labs(title = "Three league keys, five sets of teams", x = NULL, y = NULL, caption = "Viz: sdvplotR") +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), axis.text.x = element_blank(), plot.title = element_text(face = "bold"))
```

![Five rows of eight logos: cricket's countries, Indian Premier League
clubs, Big Bash clubs, national basketball teams and national hockey
teams.](cricket-national-teams-viz_files/figure-html/logo-wall-1.png)

## Load the tables and matches

``` r

espn <- function(path, columns, season) {
  page <- jsonlite::fromJSON(
    paste0("https://site.api.espn.com/apis/v2/sports/", path, "/standings?season=", season),
    simplifyVector = FALSE
  )
  bind_rows(lapply(page$children, \(group) {
    bind_rows(lapply(group$standings$entries, \(entry) {
      stat <- \(name) Find(\(s) identical(s$name, name), entry$stats)$value
      bind_cols(
        tibble(group = group$name, team_id = entry$team$id, team = entry$team$displayName),
        as_tibble(sapply(columns, stat, simplify = FALSE))
      )
    }))
  }))
}
world_cup <- espn("cricket/8604", c("rank", "matchesPlayed", "matchesWon", "netrr"), 2026)
points <- c("wins", "losses", "pointsFor", "pointsAgainst")
basketball <- bind_rows(
  men = espn("basketball/mens-olympics-basketball", points, 2024),
  women = espn("basketball/womens-olympics-basketball", points, 2024),
  .id = "event"
)

# every 2026 match of four T20 competitions: the side that batted first, its total, the result
t20 <- c(t20_world_cup = 8604, caribbean = 8623, big_bash = 8044, bangladesh = 8653)
first_innings <- \(side) Find(\(x) identical(as.integer(x$period), 1L), side$linescores)
matches <- bind_rows(lapply(names(t20), \(name) {
  page <- jsonlite::fromJSON(
    sprintf("https://site.api.espn.com/apis/site/v2/sports/cricket/%s/scoreboard?limit=500&dates=2026", t20[[name]]),
    simplifyVector = FALSE
  )
  bind_rows(lapply(page$events, \(event) {
    match <- event$competitions[[1]]
    first <- Find(\(side) isTRUE(first_innings(side)$isBatting), match$competitors)
    if (is.null(first)) return(NULL) # not started, or washed out
    second <- Find(\(side) side$id != first$id, match$competitors)
    tibble(
      tournament = name, date = as.Date(event$date), first_id = first$id, second_id = second$id,
      runs = first_innings(first)$runs, wickets = first_innings(first)$wickets,
      overs = first_innings(first)$overs, result = match$status$summary
    )
  }))
}))
```

These calls are read from a snapshot taken on December 26, 2026, because
the site does not call ESPN when it is built.
`data-raw/article_fixtures.R` takes it with the same code.

## 2. The T20 World Cup’s groups

Net run rate is a team’s runs per over minus its opponents’. It breaks
ties on points, and the top two of each group went on to the Super
Eights.

``` r

groups <- world_cup |>
  filter(!grepl("Super", group)) |>
  mutate(known = !is.na(sdv_resolve(team_id, "cricket", id_system = "team_id")))
filter(groups, !known)$team # not in the index: drawn by name
#> [1] "Italy"

ggplot(groups, aes(netrr, matchesWon)) +
  geom_vline(xintercept = 0, colour = "grey75", linetype = "dashed") +
  geom_text(aes(label = team), data = filter(groups, !known), fontface = "bold", colour = "grey35", hjust = 0, nudge_x = 0.03) +
  geom_sdv_logos(aes(team = team_id), data = filter(groups, known), league = "cricket", id_system = "team_id", width = 0.1) +
  facet_wrap(~group) +
  scale_x_continuous(expand = expansion(mult = 0.1)) +
  scale_y_continuous(breaks = 0:4, limits = c(-0.3, 4.3)) +
  labs(
    title = "Men's T20 World Cup 2026, group stage", subtitle = "Four matches each",
    x = "Net run rate (runs per over)", y = "Matches won", caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"),
    plot.title = element_text(face = "bold")
  )
```

![Four panels, one per group of the 2026 men's T20 World Cup, each
plotting its five teams' wins against their net run rate with the
national team's logo as the
point.](cricket-national-teams-viz_files/figure-html/world-cup-1.png)

## 3. The Caribbean Premier League, from its matches

The result line says who won and how: by runs, the side that batted
first, by wickets, the side that chased. That is enough for a table:

``` r

decided <- matches |>
  filter(grepl("by [0-9]+ (run|wkt)", result)) |>
  mutate(first_won = grepl("by [0-9]+ run", result))

cpl <- filter(decided, tournament == "caribbean")
bind_rows(
  transmute(cpl, team_id = first_id, won = first_won, how = "batting"),
  transmute(cpl, team_id = second_id, won = !first_won, how = "chasing")
) |>
  summarise(
    played = n(), batting = sum(won[how == "batting"]), chasing = sum(won[how == "chasing"]),
    .by = team_id
  ) |>
  left_join(select(sdv_teams("cricket"), team_id, name), by = "team_id") |>
  # the Kingsmen are new in 2026 and not in the index: a missing id draws no logo
  mutate(
    team_id = if_else(is.na(name), NA, team_id), name = coalesce(name, "Jamaica Kingsmen"),
    won = batting + chasing, pct = won / played
  ) |>
  arrange(desc(pct), desc(won)) |>
  select(team_id, name, played, won, batting, chasing, pct) |>
  gt() |>
  gt_sdv_logos(columns = team_id, league = "cricket", id_system = "team_id", height = 30) |>
  cols_label(
    team_id = "", name = "Team", played = "Played", won = "Won", batting = "Batting first",
    chasing = "Chasing", pct = "Win share"
  ) |>
  tab_spanner("Wins", c(batting, chasing)) |>
  sub_missing(team_id, missing_text = "") |>
  fmt_percent(pct, decimals = 0) |>
  tab_header(title = "Caribbean Premier League 2026", subtitle = "Every decided match, playoffs included") |>
  tab_source_note("Data: ESPN | Table: sdvplotR") |>
  gt_theme_sdv()
```

[TABLE]

## 4. Olympic basketball, Paris 2024

`"fiba"` has one team per country and event, because ESPN numbers the
men’s and women’s teams apart. The ids from the two standings need no
sorting out:

``` r

basketball |>
  mutate(
    games = wins + losses, ppg = pointsFor / games, opp_ppg = pointsAgainst / games,
    event = c(men = "Men", women = "Women")[event]
  ) |>
  ggplot(aes(ppg, opp_ppg)) +
  # the reversed axis turns the line of equal points over
  geom_abline(slope = -1, intercept = 0, colour = "grey70", linetype = "dashed") +
  geom_sdv_logos(aes(team = team_id), league = "fiba", id_system = "team_id", width = 0.09) +
  facet_wrap(~event, scales = "free") +
  scale_x_continuous(expand = expansion(mult = 0.1)) +
  scale_y_reverse(expand = expansion(mult = 0.1)) +
  labs(
    title = "Olympic basketball, Paris 2024",
    subtitle = "Per game; above the dashed line a team outscored its opponents",
    x = "Points scored", y = "Points allowed", caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"),
    plot.title = element_text(face = "bold")
  )
```

![Two panels, the men's and women's Olympic basketball tournaments of
2024, each plotting twelve national teams' points scored per game
against points allowed per game with the team's logo as the point. The
United States are at the top right of
both.](cricket-national-teams-viz_files/figure-html/olympics-1.png)

## 5. Recipe: how many runs are enough?

**The brief:** you captain a T20 side that bats first and reaches 160
with three overs left. Do you play safe for 180 or swing for 200 and
risk being bowled out? You need to know what each total is worth.

**The data:** the 2026 matches of the men’s T20 World Cup and of the
Caribbean, Big Bash and Bangladesh leagues that had a winner and a full
first innings, 20 overs or ten wickets. Ties and rain-adjusted results
are out.

**The test:** a logistic curve from the first innings total to the
chance that the side defended it. Then leave each competition out, fit
on the other three and see whether the curve beats saying the same
chance for every match.

``` r

full <- decided |>
  filter(overs == 20 | wickets == 10, !grepl("DLS|D/L", result))
curve <- glm(first_won ~ runs, binomial, full)
even <- -coef(curve)[["(Intercept)"]] / coef(curve)[["runs"]]
chance <- \(runs) predict(curve, data.frame(runs = runs), type = "response")

competition <- c(
  t20_world_cup = "T20 World Cup", caribbean = "Caribbean Premier League",
  big_bash = "Big Bash League", bangladesh = "Bangladesh Premier League"
)
# Brier score: the mean squared miss of a forecast, 0 is perfect
held_out <- bind_rows(lapply(names(competition), \(key) {
  train <- filter(full, tournament != key)
  test <- filter(full, tournament == key)
  fit <- glm(first_won ~ runs, binomial, train)
  tibble(
    competition = competition[[key]], matches = nrow(test),
    from_total = mean((predict(fit, test, type = "response") - test$first_won)^2),
    same_chance = mean((mean(train$first_won) - test$first_won)^2)
  )
}))
```

``` r

set.seed(2026)
shown <- full |>
  mutate(
    y = if_else(first_won, 1.12, -0.12) + runif(n(), -0.07, 0.07),
    known = !is.na(suppressWarnings(sdv_resolve(first_id, "cricket", id_system = "team_id")))
  )
line <- tibble(runs = seq(min(full$runs), max(full$runs)), pct = chance(runs))
is_logo <- shown$tournament == "t20_world_cup" & shown$known

ggplot(shown, aes(runs, y)) +
  geom_hline(yintercept = 0.5, colour = "grey80", linetype = "dashed") +
  geom_line(aes(y = pct), data = line, colour = "#d1495b", linewidth = 1.2) +
  geom_point(data = shown[!is_logo, ], colour = "grey70", size = 1.8) +
  geom_sdv_logos(aes(team = first_id), data = shown[is_logo, ], league = "cricket", id_system = "team_id", width = 0.032) +
  annotate("text", x = min(full$runs), y = c(1.27, -0.27), label = c("Defended", "Chased down"), hjust = 0, fontface = "bold") +
  scale_x_continuous(breaks = seq(80, 260, 20)) +
  scale_y_continuous(labels = scales::label_percent(), breaks = seq(0, 1, 0.25)) +
  labs(
    title = "How many runs are enough in a T20?",
    subtitle = "First-innings totals of 2026. Logos: World Cup sides; dots: three T20 leagues. Red: the chance of defending.",
    x = "First-innings total", y = "Chance of defending it", caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"))
```

![First-innings totals in T20 matches against the chance of defending
them. Winning totals sit along the top and losing ones along the bottom,
World Cup totals drawn as the batting side's logo, with an S-shaped
curve that crosses 50% a little above 170
runs.](cricket-national-teams-viz_files/figure-html/enough-chart-1.png)

``` r

gt(held_out) |>
  cols_label(
    competition = "Left out", matches = "Matches", from_total = "Curve", same_chance = "Same chance for all"
  ) |>
  fmt_number(c(from_total, same_chance), decimals = 3) |>
  tab_header(title = "The curve on matches it hasn't seen", subtitle = "Brier score, lower is better") |>
  tab_source_note("Data: ESPN | Table: sdvplotR") |>
  gt_theme_sdv()
```

| The curve on matches it hasn't seen |         |       |                     |
|-------------------------------------|---------|-------|---------------------|
| Brier score, lower is better        |         |       |                     |
| Left out                            | Matches | Curve | Same chance for all |
| T20 World Cup                       | 52      | 0.144 | 0.283               |
| Caribbean Premier League            | 33      | 0.175 | 0.250               |
| Big Bash League                     | 11      | 0.075 | 0.248               |
| Bangladesh Premier League           | 27      | 0.177 | 0.244               |
| Data: ESPN \| Table: sdvplotR       |         |       |                     |

**The answer:** 173 is an even bet. From there every ten runs matter:
160 was defended 31% of the time on the curve, 180 61% and 200 85%. So
going from 180 to 200 adds about 23 points of winning chance, and
stopping at 160 costs about 30. Swinging pays only if it takes you to
200 clearly more often than it leaves you near 160.

**Before you rely on it:** 123 matches is a small sample, and only 11
are from the Big Bash, whose season had just begun. The curve doesn’t
know the ground, the dew or who was bowling, and a strong side makes a
big total and defends it for the same reason. It did beat the constant
guess in all four competitions left out.

## Related articles

- [Lacrosse, Footy, Rugby and Volleyball
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/new-team-sports-viz.md)
- [International Basketball
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/intl-basketball-viz.md)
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
