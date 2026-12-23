# Formula 1 Visualizations

On this page

sdvplotR knows 31 Formula 1 constructors by the ids that
[Jolpica](https://github.com/jolpica/jolpica-f1), the open results
database, uses. So its results join to logos and team colors with
nothing to look up. This page draws the 2026 season, all 23 races:

- the constructors’ race, round by round;
- the top ten drivers;
- who gains places on Sunday;
- whether some circuits make qualifying count for more, and what the
  grid is worth everywhere.

``` r

library(sdvplotR)
library(ggplot2)
library(dplyr)
library(gt)
```

## Load the results

Jolpica gives 100 rows a request, so a season takes five or six. It is a
free server that allows four requests a second, so leave a pause between
them. 2014 is when the hybrid engines arrived, a fair place to start.

``` r

season <- 2026
page <- function(year, offset) {
  url <- sprintf("https://api.jolpi.ca/ergast/f1/%d/results.json?limit=100&offset=%d", year, offset)
  Sys.sleep(0.5)
  jsonlite::fromJSON(url, simplifyVector = FALSE)$MRData
}
# one row per driver and race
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
```

These calls are read from a snapshot taken on December 23, 2026, because
the site does not call Jolpica when it is built.
`data-raw/article_fixtures.R` takes it with the same code, plus a retry
for when the server is busy. It holds 5,611 rows from 275 races.

## 1. The race for the constructors’ title

One line per team in the color Formula 1 gives it on screen, with the
logo where the line ends. The points are from the Grands Prix alone.
Sprint races are a separate feed, so the totals run a little under the
official ones.

``` r

now <- filter(results, season == 2026)
rounds <- max(now$round)
race <- now |>
  summarise(points = sum(points), .by = c(team_id, round)) |>
  arrange(team_id, round) |>
  mutate(total = cumsum(points), .by = team_id)
final <- filter(race, round == rounds) |> arrange(total)
# from the last team up, keep each logo clear of the one below
final$spot <- Reduce(\(below, total) max(total, below + 34), final$total, accumulate = TRUE)
teams <- sdv_team_colors("f1", final$team_id, id_system = "team_id")

ggplot(race, aes(round, total)) +
  geom_line(aes(colour = team_id), linewidth = 1.1) +
  geom_segment(aes(xend = rounds + 1, yend = spot, colour = team_id), data = final, alpha = 0.5) +
  geom_sdv_logos(
    aes(x = rounds + 1.8, y = spot, team = team_id),
    data = final, league = "f1", id_system = "team_id", height = 0.05
  ) +
  geom_text(aes(x = rounds + 3, y = spot, label = total), data = final, colour = "grey15", hjust = 0) +
  scale_colour_manual(values = teams, guide = "none") +
  scale_x_continuous(breaks = seq(1, rounds, 2), limits = c(1, rounds + 4)) +
  labs(
    title = "The constructors' race, 2026", x = "Round", y = "Points in Grands Prix",
    caption = "Data: Jolpica. Sprints not included | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"))
```

![Lines of each 2026 Formula 1 constructor's running points total by
round in team colors, with the team's logo and total at the end.
Mercedes finish well clear on 671, ahead of Ferrari on 484, Red Bull on
465 and McLaren on
430.](formula-1-viz_files/figure-html/title-race-1.png)

## 2. The drivers

A position that isn’t a number (`"R"` for retired, `"D"` for
disqualified) means the driver wasn’t classified.

``` r

classified <- \(position_text) grepl("^[0-9]+$", position_text)

now |>
  arrange(round) |>
  summarise(
    team_id = last(team_id), points = sum(points), wins = sum(position == 1), podiums = sum(position <= 3),
    poles = sum(grid == 1), out = sum(!classified(position_text)), .by = driver
  ) |>
  arrange(desc(points), desc(wins)) |>
  head(10) |>
  relocate(team_id) |>
  gt() |>
  gt_sdv_logos(columns = team_id, league = "f1", id_system = "team_id", height = 22) |>
  cols_label(
    team_id = "", driver = "Driver", points = "PTS", wins = "Wins", podiums = "Podiums",
    poles = "First on grid", out = "Not classified"
  ) |>
  tab_header(title = "Formula 1's top ten, 2026", subtitle = "Grands Prix only, all 23 rounds") |>
  tab_source_note("Data: Jolpica | Viz: sdvplotR") |>
  gt_theme_athletic()
```

| Formula 1's top ten, 2026 |  |  |  |  |  |  |
|----|----|----|----|----|----|----|
| Grands Prix only, all 23 rounds |  |  |  |  |  |  |
|  | Driver | PTS | Wins | Podiums | First on grid | Not classified |
| ![Mercedes](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/50/5042143cdc4fda9201fea3e1f43a840911cf93c840c7507879f11f98fc1e70ba.svg) | Andrea Kimi Antonelli | 411 | 10 | 18 | 7 | 0 |
| ![Red Bull](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/5e/5ef84a4e539c1b1759ebd6bf6d7b5a86120f6be0e436c625f292d9e6dcdaecd5.svg) | Max Verstappen | 321 | 5 | 14 | 3 | 3 |
| ![Mercedes](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/50/5042143cdc4fda9201fea3e1f43a840911cf93c840c7507879f11f98fc1e70ba.svg) | George Russell | 260 | 3 | 9 | 6 | 2 |
| ![Ferrari](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/5d/5d7d802deae2f487c0d60d06ade69834296d8c61f6bfeb9f5f184dfcc64a3886.svg) | Lewis Hamilton | 256 | 1 | 7 | 1 | 1 |
| ![McLaren](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/72/728a5ed3022c352728486ad79114beba079c42f69554900c53f67223ff97d39e.svg) | Lando Norris | 251 | 3 | 7 | 4 | 4 |
| ![Ferrari](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/5d/5d7d802deae2f487c0d60d06ade69834296d8c61f6bfeb9f5f184dfcc64a3886.svg) | Charles Leclerc | 228 | 1 | 6 | 0 | 2 |
| ![McLaren](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/72/728a5ed3022c352728486ad79114beba079c42f69554900c53f67223ff97d39e.svg) | Oscar Piastri | 179 | 0 | 5 | 0 | 3 |
| ![Red Bull](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/5e/5ef84a4e539c1b1759ebd6bf6d7b5a86120f6be0e436c625f292d9e6dcdaecd5.svg) | Isack Hadjar | 130 | 0 | 3 | 1 | 2 |
| ![RB F1 Team](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/e3/e38530d7abcc5ee831ac500326f6fcd12bf68c9d679137a46d096d38de1b3f61.svg) | Liam Lawson | 84 | 0 | 0 | 0 | 1 |
| ![Alpine F1 Team](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/88/884d4f6b871b572b1b0e773270bc414fb343ad5f27269c42359a47824a99a298.svg) | Pierre Gasly | 52 | 0 | 0 | 1 | 2 |
| Data: Jolpica \| Viz: sdvplotR |  |  |  |  |  |  |

sdvplotR’s driver photos go by ESPN athlete ids
(`gt_sdv_headshots(league = "f1")`), which Jolpica doesn’t carry. The
Python version has a photo for each of Jolpica’s own ids.

## 3. Who gains places on Sunday?

The average gap between where a driver started and finished, counting
only the races they finished. A driver who stops in the last few laps
still gets a position, so the filter asks for the status too. Drivers
near the front have little to gain, so the label shows each one’s
average start.

``` r

finished <- \(position_text, status) classified(position_text) & grepl("Finished|Lap", status)

moves <- now |>
  filter(finished(position_text, status), grid > 0) |>
  arrange(round) |>
  summarise(team_id = last(team_id), gained = mean(grid - position), start = mean(grid), races = n(), .by = driver) |>
  filter(races >= 10) |>
  mutate(label = reorder(sprintf("%s (%.0f)", driver, start), gained))

ggplot(moves, aes(gained, label)) +
  geom_col(aes(fill = team_id), width = 0.7) +
  geom_vline(xintercept = 0, linewidth = 0.4) +
  geom_sdv_logos(
    aes(x = gained + ifelse(gained >= 0, 0.35, -0.35), team = team_id),
    league = "f1", id_system = "team_id", height = 0.035
  ) +
  scale_fill_manual(values = teams, guide = "none") +
  scale_x_continuous(expand = expansion(mult = 0.1)) +
  labs(
    title = "Who gains places on Sunday, 2026",
    x = "Average places gained from the grid, in races finished", y = NULL,
    caption = "In brackets: average start. Data: Jolpica | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )
```

![Horizontal bars of the average places each 2026 Formula 1 driver
gained or lost between the grid and the finish, in team colors with team
logos.](formula-1-viz_files/figure-html/places-gained-1.png)

## 4. Recipe: does the circuit decide how much qualifying matters?

**The brief:** you write the Friday preview. Everyone says qualifying is
everything in Monaco and nothing much at Spa, so you’d like a number for
each circuit: how closely does the finish follow the grid here? Then
you’d lean on qualifying where the number is high. Is that number real?

**The data:** every race since 2014. Rank the starters by grid and by
result, and correlate the two ranks. A race that finishes in grid order
scores 1, and one where the grid told you nothing scores 0. Pit-lane
starters go to the back, drivers who withdrew are left out, and so is
Spa in 2021, which counted after a few laps behind the safety car. The
method is the Python page’s, [Formula 1 in
sdvplot](https://sdvplot.sportsdataverse.org/docs/tutorials/leagues/formula-1#recipe-does-the-circuit-decide-how-much-qualifying-matters),
which shows more of the working.

``` r

starters <- results |>
  filter(max(laps) > 10, .by = c(season, round)) |>
  filter(position_text != "W") |>
  mutate(grid = if_else(grid == 0, 99, grid)) # 0 is a start from the pit lane
races <- starters |>
  summarise(follows = cor(rank(grid), rank(position)), .by = c(season, round, circuit))

known <- filter(races, season <= 2022)
circuits <- summarise(known, then = mean(follows), races = n(), .by = circuit)
```

**The test:** if the numbers belong to the circuits, they should come
back. Forecast each race from 2023 on with its circuit’s own average
from 2014 to 2022, and again with one number for every race.

``` r

test <- filter(races, season > 2022) |> inner_join(circuits, by = "circuit")
test |>
  summarise(
    races = n(),
    one_number = sqrt(mean((follows - mean(known$follows))^2)),
    own_average = sqrt(mean((follows - then)^2))
  )
#>   races one_number own_average
#> 1    88   0.197711   0.2148928
```

Those are typical misses, so lower is better. The circuit’s own average
does no better than one number for everywhere. If anything it’s a touch
worse, though that gap is within luck. Counting only the drivers who
finished gives the same answer.

**The chart:** each dot is a circuit. If circuits had a lasting number,
the dots would climb along the dashed line. They make a cloud.

``` r

names <- c(
  monaco = "Monaco", spa = "Spa", monza = "Monza", hungaroring = "Hungaroring", silverstone = "Silverstone",
  suzuka = "Suzuka", marina_bay = "Singapore", interlagos = "Interlagos", catalunya = "Barcelona",
  bahrain = "Bahrain", albert_park = "Melbourne", red_bull_ring = "Austria", americas = "Austin",
  rodriguez = "Mexico City", baku = "Baku", villeneuve = "Montreal", shanghai = "Shanghai", yas_marina = "Abu Dhabi"
)
again <- test |>
  summarise(then = first(then), races = first(races), after = mean(follows), later = n(), .by = circuit) |>
  filter(races >= 3, later >= 3) |>
  mutate(
    name = names[circuit],
    left = circuit %in% c("monza", "catalunya", "villeneuve"),
    below = circuit %in% c("monaco", "bahrain", "rodriguez")
  )
stopifnot(!anyNA(again$name))

ggplot(again, aes(then, after)) +
  geom_abline(linetype = "dashed", colour = "grey60") +
  geom_point(aes(colour = circuit == "monaco"), size = 3) +
  geom_text(aes(label = name, hjust = if_else(left, 1.15, -0.15), vjust = if_else(below, 1.4, -0.3)), size = 3.4) +
  scale_colour_manual(values = c("grey25", "#e10600"), guide = "none") +
  scale_x_continuous(expand = expansion(mult = c(0.08, 0.16))) +
  labs(
    title = "A circuit's past says little about its next race",
    x = "How closely races followed the grid, 2014 to 2022", y = "The same circuits, 2023 to 2026",
    caption = "Circuits with three or more races on both sides. Data: Jolpica | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"))
```

![Scatter of 18 Formula 1 circuits by how closely races followed the
grid in 2014 to 2022 against 2023 to 2026, a loose cloud with each
circuit named and Monaco in
red.](formula-1-viz_files/figure-html/circuits-1.png)

The correlation across those 18 circuits is 0.19.

**What the grid is worth everywhere:** drop the circuits, and the grid
is steady enough to use. The bars are how often each place won from 2014
to 2025, and each logo is one of this season’s winners, stacked on the
place they started from.

``` r

past <- starters |>
  filter(season < 2026, grid <= 20) |>
  summarise(won = 100 * mean(position == 1), .by = grid) |>
  arrange(grid)
winners <- filter(now, position == 1) |>
  arrange(grid, team_id) |>
  mutate(stack = row_number() - 1, .by = grid) |>
  left_join(past, by = "grid")

ggplot(past, aes(grid, won)) +
  geom_col(fill = "grey86", width = 0.8) +
  geom_sdv_logos(
    aes(y = won + 5 + 5.5 * stack, team = team_id),
    data = winners, league = "f1", id_system = "team_id", height = 0.04
  ) +
  scale_x_continuous(breaks = past$grid, labels = sprintf("%d\n%.0f%%", past$grid, past$won)) +
  labs(
    title = "Where the winners started: 2014 to 2025 (bars) and 2026 (logos)",
    x = "Place on the grid, and how often it won", y = NULL, caption = "Data: Jolpica | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), axis.text.y = element_blank(), plot.title = element_text(face = "bold"))
```

![Bars of how often each grid place won a Grand Prix from 2014 to 2025:
54 percent from first, 24 from second, 11 from third. A logo for each
2026 winner is stacked over the place it started from, 15 of the 23 over
first and one over 19th.](formula-1-viz_files/figure-html/winners-1.png)

**The answer:** not in a way you can use. How closely races followed the
grid at a circuit from 2014 to 2022 says little about the seasons since,
and forecasting a race from its circuit’s own history missed by as much
as using one number everywhere. Monaco was above the middle both times,
but so were Barcelona and Abu Dhabi. So write the same thing for every
track: pole has won a little over half the time and the front row about
four times in five. In 2026 pole won 15 of the 23. It’s never certain,
though: Andrea Kimi Antonelli won at Monza from 19th.

**Before you rely on it:** each circuit has one race a year, so this
test could miss a small real difference. It measures how the finish
follows the grid, which isn’t the same as how hard it is to overtake: at
a track with no passing, a safety car or a wall still shuffles the
order. The front row’s record also belongs partly to the cars, since the
fastest car tends to start first.

## Related articles

- [Golf, Tennis, UFC and
  NASCAR](https://sdvplotR.sportsdataverse.org/articles/individual-sports-viz.md)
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
