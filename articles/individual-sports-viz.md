# Golf, Tennis, UFC and NASCAR Visualizations

On this page

These sports have players instead of teams, so there are no logos or
team colors to draw. What sdvplotR has is the players’ photos: give any
headshot helper an ESPN athlete id and `league = "golf"`, `"tennis"`,
`"mma"` or `"racing"`. This page draws:

- the golfers who won more than once in 2026;
- the ATP top ten, with a flag where ESPN has no photo;
- a UFC fight card as a table;
- how the NASCAR Cup Series top ten finished their races;
- how safe a golf lead is with one round to play, checked against twelve
  seasons.

``` r

library(sdvplotR)
library(ggplot2)
library(dplyr)
library(gt)
```

## From an id to a photo

[`sdv_headshot_url()`](https://sdvplotR.sportsdataverse.org/reference/sdv_headshot_url.md)
turns an id into an image address. The same number can be a different
person in another sport, so the league matters:

``` r

sdv_headshot_url("9478", "golf") # Scottie Scheffler
#> [1] "https://a.espncdn.com/combiner/i?img=/i/headshots/golf/players/full/9478.png"
sdv_headshot_url("3782", "tennis") # Carlos Alcaraz
#> [1] "https://a.espncdn.com/combiner/i?img=/i/headshots/tennis/players/full/3782.png"
sdv_headshot_url("4705658", "mma") # Alex Pereira
#> [1] "https://a.espncdn.com/combiner/i?img=/i/headshots/mma/players/full/4705658.png"
sdv_headshot_url("4539", "racing") # Kyle Larson
#> [1] "https://a.espncdn.com/combiner/i?img=/i/headshots/rpm/players/full/4539.png"
```

An address is not a promise that ESPN has the photo.
[`geom_sdv_headshots()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_headshots.md)
skips a player without one and warns, which leaves a hole in the chart.
To put something else there, ask first:

``` r

has_photo <- function(player_id, league) {
  vapply(sdv_headshot_url(player_id, league), \(url) {
    # no connection counts as no photo
    tryCatch(
      curl::curl_fetch_memory(url, curl::new_handle(nobody = TRUE, timeout = 10))$status_code == 200,
      error = \(e) FALSE
    )
  }, logical(1), USE.NAMES = FALSE)
}

has_photo(c("3782", "9250"), "tennis") # Carlos Alcaraz, Ben Shelton
#> [1]  TRUE FALSE
```

## Load the season

ESPN’s public JSON has all four sports. Golf comes back as one long list
for the year, a row per player per tournament here, with each round’s
score against par:

``` r

season <- 2026
espn <- function(path) {
  jsonlite::fromJSON(paste0("https://site.api.espn.com/apis/", path), simplifyVector = FALSE)
}
# a round's score against par: "-3", "+2", "E" for even; "-" or nothing when it was not played
to_par <- function(player, round) {
  line <- Filter(\(l) l$period == round && !isTRUE(l$isPlayoff), player$linescores)
  score <- if (length(line)) line[[1]]$displayValue
  if (is.null(score)) score <- NA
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
atp_date <- as.Date(ranking$update)
ufc_card <- card$name
```

These calls are read from a snapshot taken on December 23, 2026, because
the site does not call ESPN’s data service when it is built.
`data-raw/article_fixtures.R` takes it with the same code.

## 1. Golf: who won more than once

`order` is the finishing order, with playoffs settled, so the winner is
the player at 1. Leave out the team events, the qualifying school and
the unofficial Hero World Challenge.

``` r

wins <- golf |>
  filter(order == 1, !grepl("Presidents Cup|Zurich|Q-School|Hero World Challenge", event)) |>
  count(player_id, player, name = "wins") |>
  filter(wins >= 2) |>
  arrange(wins, desc(player)) |>
  mutate(player = factor(player, levels = player))

ggplot(wins, aes(wins, player)) +
  geom_col(fill = "#2a6f4e", width = 0.6) +
  geom_sdv_headshots(aes(x = wins + 0.2, player_id = player_id), league = "golf", height = 0.12) +
  scale_x_continuous(breaks = 0:3, limits = c(0, 3.5), expand = c(0, 0)) +
  labs(
    title = "More than one PGA Tour win in 2026", x = "Wins", y = NULL,
    caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )
```

![Horizontal bars of PGA Tour wins in 2026 for the eight golfers who won
at least twice, with each golfer's photo at the end of the bar. Scottie
Scheffler, Wyndham Clark and Chris Gotterup lead with
three.](individual-sports-viz_files/figure-html/golf-wins-1.png)

## 2. Tennis: the ATP top ten, and players with no photo

ESPN has no photo for several of today’s best players. A flag can stand
in: the rankings carry one for every player, and
[`ggpath::geom_from_path()`](https://mrcaseb.github.io/ggpath/reference/geom_from_path.html)
draws any image from its address.

``` r

atp <- mutate(
  atp,
  photo = has_photo(player_id, "tennis"),
  player = factor(player, levels = rev(player))
)

ggplot(atp, aes(points, player)) +
  geom_col(fill = "#3a6ea8", width = 0.6) +
  geom_sdv_headshots(
    aes(x = points + 600, player_id = player_id),
    data = filter(atp, photo), league = "tennis", height = 0.09
  ) +
  ggpath::geom_from_path(aes(x = points + 600, path = flag), data = filter(atp, !photo), height = 0.06) +
  scale_x_continuous(labels = scales::label_comma(), limits = c(0, 11500), expand = c(0, 0)) +
  labs(
    title = paste("ATP top ten,", format(atp_date, "%B %d, %Y")), x = "Ranking points", y = NULL,
    caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )
```

![Horizontal bars of ranking points for the ATP top ten, with each
player's photo at the end of the bar, or a flag for the players ESPN has
no photo of.](individual-sports-viz_files/figure-html/atp-top-ten-1.png)

## 3. UFC: a fight card as a table

The main card of UFC 335, the last numbered event of 2026.
[`gt_sdv_headshots()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_headshots.md)
turns the id columns into photos. ESPN spells a knockout `Kotko`, so
write it out.

``` r

ufc |>
  mutate(result = if_else(result == "Kotko", "KO/TKO", result)) |>
  gt() |>
  gt_sdv_headshots(columns = c(winner_id, loser_id), league = "mma", height = 40) |>
  cols_label(
    weight = "", winner_id = "", winner = "Winner", loser_id = "", loser = "Loser",
    result = "Result", round = "Round", time = "Time"
  ) |>
  tab_header(title = ufc_card, subtitle = "Main card, December 12, 2026") |>
  tab_source_note("Data: ESPN | Viz: sdvplotR") |>
  gt_theme_athletic()
```

| UFC 335: Oliveira vs. Lopes |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Main card, December 12, 2026 |  |  |  |  |  |  |  |
|  |  | Winner |  | Loser | Result | Round | Time |
| Lightweight | ![Player 4881999 headshot](https://a.espncdn.com/combiner/i?img=/i/headshots/mma/players/full/4881999.png) | Diego Lopes | ![Player 2504169 headshot](https://a.espncdn.com/combiner/i?img=/i/headshots/mma/players/full/2504169.png) | Charles Oliveira | KO/TKO | 1 | 0:58 |
| Heavyweight | ![Player 4705658 headshot](https://a.espncdn.com/combiner/i?img=/i/headshots/mma/players/full/4705658.png) | Alex Pereira | ![Player 4217395 headshot](https://a.espncdn.com/combiner/i?img=/i/headshots/mma/players/full/4217395.png) | Sergei Pavlovich | KO/TKO | 2 | 2:28 |
| Flyweight | ![Player 3027545 headshot](https://a.espncdn.com/combiner/i?img=/i/headshots/mma/players/full/3027545.png) | Brandon Moreno | ![Player 4375156 headshot](https://a.espncdn.com/combiner/i?img=/i/headshots/mma/players/full/4375156.png) | Charles Johnson | Decision | 3 | 5:00 |
| Catch Weight | ![Player 3894823 headshot](https://a.espncdn.com/combiner/i?img=/i/headshots/mma/players/full/3894823.png) | Jared Gordon | ![Player 2502364 headshot](https://a.espncdn.com/combiner/i?img=/i/headshots/mma/players/full/2502364.png) | King Green | Decision | 3 | 5:00 |
| Light Heavyweight | ![Player 5292022 headshot](https://a.espncdn.com/combiner/i?img=/i/headshots/mma/players/full/5292022.png) | Damian Pinas | ![Player 5282842 headshot](https://a.espncdn.com/combiner/i?img=/i/headshots/mma/players/full/5282842.png) | Chris Ewert | KO/TKO | 1 | 2:31 |
| Data: ESPN \| Viz: sdvplotR |  |  |  |  |  |  |  |

## 4. NASCAR: how the top ten finished their races

Racing works the same way with `league = "racing"`. ESPN has photos of
the leading Cup Series drivers but of few in IndyCar, so use
`has_photo()` first there. Formula 1 drivers have their own key,
`league = "f1"`.

A win is also a top-five, and a top-five is also a top-ten, so subtract
to stack them:

``` r

cup <- mutate(cup, driver = factor(sub(".* ", "", driver), levels = sub(".* ", "", driver)))
finishes <- bind_rows(
  transmute(cup, driver, finish = "Wins", races = wins),
  transmute(cup, driver, finish = "Other top-fives", races = top5 - wins),
  transmute(cup, driver, finish = "Other top-tens", races = top10 - top5)
) |>
  mutate(finish = factor(finish, levels = c("Other top-tens", "Other top-fives", "Wins")))

ggplot(finishes, aes(driver, races)) +
  geom_col(aes(fill = finish), width = 0.65) +
  geom_sdv_headshots(
    aes(y = top10, player_id = driver_id),
    data = cup, league = "racing", height = 0.13, vjust = 0
  ) +
  scale_fill_manual(
    values = c("Wins" = "#8a1c1c", "Other top-fives" = "#d9705f", "Other top-tens" = "#f0c9bf"),
    breaks = c("Wins", "Other top-fives", "Other top-tens")
  ) +
  scale_y_continuous(limits = c(0, 28), expand = c(0, 0)) +
  labs(
    title = "The NASCAR Cup Series top ten, 2026, in order of the final standings",
    x = NULL, y = "Races", fill = NULL, caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom", panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(), plot.title = element_text(face = "bold")
  )
```

![Stacked bars of wins, other top-fives and other top-tens for the ten
leading NASCAR Cup Series drivers of 2026 in order of the final
standings, each topped by the driver's
photo.](individual-sports-viz_files/figure-html/cup-finishes-1.png)

## 5. Recipe: how safe is a 54-hole lead?

**The brief:** it’s Saturday night and your golfer leads by three with
one round to play. Do you clear Sunday afternoon for a win, or for a
collapse? How big does the lead have to be?

**The data:** the PGA Tour’s stroke-play events of 2015 to 2025. In 351
of them one player led alone after three rounds. Count how often that
player won, by the size of the lead. The counts below come from the
Python version of this recipe, [Golf, tennis, UFC and NASCAR in
sdvplot](https://sdvplot.sportsdataverse.org/docs/tutorials/leagues/individual-sports),
which downloads those seasons and shows every step.

``` r

held <- tibble(
  shots = 1:5, # 5 is five or more
  leaders = c(161, 76, 50, 37, 27),
  won = c(49, 34, 25, 30, 23)
) |>
  mutate(rate = won / leaders)
stopifnot(sum(held$leaders) == 351)
```

**The test:** 2026 is not in those counts, so it can check them. `golf`
from above has every round. Leave out pairs golf (Zurich), points
instead of strokes (Barracuda), the TOUR Championship, the qualifying
school and the Hero World Challenge. Asking for 25 players with four
rounds drops team cups, exhibitions and events cut short.

``` r

now <- golf |>
  filter(!grepl("zurich|barracuda|tour championship|hero world|q-school", event, ignore.case = TRUE)) |>
  mutate(after3 = r1 + r2 + r3) |>
  filter(!is.na(after3), !is.na(r4)) |>
  group_by(event_no) |>
  filter(n() >= 25) |>
  arrange(after3, .by_group = TRUE) |>
  summarise(
    event = event[1], player_id = player_id[1], leader = player[1],
    lead = after3[2] - after3[1], won = order[1] == 1
  ) |>
  filter(lead > 0) |> # a shared lead is nobody's lead
  mutate(shots = pmin(lead, 5))

now |>
  group_by(shots) |>
  summarise(leaders = n(), won = sum(won)) |>
  knitr::kable()
```

| shots | leaders | won |
|------:|--------:|----:|
|     1 |      16 |   4 |
|     2 |       8 |   1 |
|     3 |       3 |   2 |
|     4 |       2 |   1 |
|     5 |       6 |   6 |

``` r


# average squared miss (the Brier score): by lead size, and giving every leader the same chance
c(
  by_lead_size = mean((held$rate[now$shots] - now$won)^2),
  plain_guess = mean((sum(held$won) / sum(held$leaders) - now$won)^2)
)
#> by_lead_size  plain_guess 
#>    0.1808150    0.2434445
```

Lower is better, so knowing the lead helped. The Python page repeats the
test on each of the twelve seasons: lead size won ten of them, not 2016
or 2023.

**The chart:** bars for the eleven past seasons, then the 2026 leaders
by two or more, faded if they lost. There were too many one-shot leaders
to draw, so that row is a count.

``` r

faces <- now |>
  filter(shots >= 2) |>
  arrange(shots, desc(won), leader) |>
  group_by(shots) |>
  mutate(x = 1.3 + 0.27 * row_number()) |>
  ungroup() |>
  mutate(photo = has_photo(player_id, "golf"))
ones <- filter(now, shots == 1)

ggplot(held, aes(rate, shots)) +
  geom_col(aes(fill = shots >= 4), width = 0.6, orientation = "y") +
  geom_text(aes(label = sprintf("%.0f%% of %d", 100 * rate, leaders)), hjust = 0, nudge_x = 0.03) +
  geom_sdv_headshots(
    aes(x = x, player_id = player_id),
    data = filter(faces, photo, won), league = "golf", height = 0.13
  ) +
  geom_sdv_headshots(
    aes(x = x, player_id = player_id),
    data = filter(faces, photo, !won), league = "golf", height = 0.13, alpha = 0.3
  ) +
  geom_text(
    aes(x = x, label = sub(" ", "\n", leader)),
    data = filter(faces, !photo), size = 2.8, lineheight = 0.9, colour = "grey55"
  ) +
  annotate(
    "text",
    x = 1.42, y = 1, hjust = 0,
    label = sprintf("%d of %d one-shot leaders won", sum(ones$won), nrow(ones))
  ) +
  annotate(
    "text",
    x = c(0, 1.42), y = 0.4, hjust = 0, fontface = "bold",
    label = c("Leaders who won, 2015 to 2025", "The 2026 leaders (faded: lost)")
  ) +
  scale_fill_manual(values = c(`TRUE` = "#2a6f4e", `FALSE` = "#b9c9bf"), guide = "none") +
  scale_x_continuous(breaks = c(0, 0.5, 1), labels = c("0%", "50%", "100%"), limits = c(0, 3.65)) +
  scale_y_reverse(breaks = 1:5, labels = c("1 shot", "2 shots", "3 shots", "4 shots", "5 or more")) +
  labs(
    title = "How safe is a 54-hole lead?", x = NULL, y = NULL,
    caption = "PGA Tour stroke play. Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), plot.title = element_text(face = "bold"))
```

![Bars of how often PGA Tour leaders after three rounds won in 2015 to
2025, by the size of the lead: 30% by one shot, 45% by two, 50% by
three, 81% by four and 85% by five or more. Beside each bar are photos
of the 2026 leaders, faded for those who
lost.](individual-sports-viz_files/figure-html/lead-chart-1.png)

**The answer:** three shots has been a coin flip. At four the odds turn
clearly your way. From 2015 to 2025 a leader by three won 25 times in
50. A leader by four won 30 times in 37, and by five or more 23 in 27.
One shot is worse than it feels: 49 wins in 161, so the field beats the
leader about seven times in ten. 2026 went the same way. All six leaders
by five or more won, and only five of the 24 who led by one or two did.

**Before you rely on it:** four shots or more came up 64 times in eleven
years, so “about four in five” could easily be seven in ten or nine in
ten, and the true step from three shots to four is probably gentler than
these bars. The size of the lead is all this looks at: it doesn’t know
how good the leader is, who is chasing, or how many are close. Shared
leads (110 of 461 past events) are left out. One of them wasn’t shared:
Jon Rahm led the 2021 Memorial by six but withdrew before the last
round, and only players with four rounds count here. And big leads do
go: Dustin Johnson led by six in Shanghai in 2017 and lost.

## Related articles

- [Logos, Wordmarks and Headshots in
  ggplot2](https://sdvplotR.sportsdataverse.org/articles/cookbook-ggplot-logos.md)
- [Leagues and
  Identifiers](https://sdvplotR.sportsdataverse.org/articles/leagues-and-identifiers.md)
- [Social
  Posting](https://sdvplotR.sportsdataverse.org/articles/social-posting.md)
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
