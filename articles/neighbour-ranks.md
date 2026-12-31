# Neighbour Ranks

On this page

A rank says where a team sits, but not how close the teams around it
are. This recipe puts one team in the middle of an 11-row table, the
five teams ranked just above it and the five just below, so the gap to
its neighbours shows next to the number.

It uses three sdvplotR helpers:
[`gt_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_logos.md)
for the logos and names,
[`gt_color_ranks()`](https://sdvplotR.sportsdataverse.org/reference/gt_color_ranks.md)
for the rank column and
[`gt_highlight_cells()`](https://sdvplotR.sportsdataverse.org/reference/gt_highlight_cells.md)
for the focal row.

``` r

library(sdvplotR)
library(gt)
```

## The data

cfbfastR’s `load_espn_cfb_team_summaries()` reads the SportsDataverse
season summary release: one row per FBS team, with each metric next to a
`_rank` column.

``` r

summaries <- as.data.frame(cfbfastR::load_espn_cfb_team_summaries(2025))
dim(summaries)
#> [1] 136 804
head(grep("_rank$", names(summaries), value = TRUE))
#> [1] "playsgame_off_rank"      "TEPA_off_rank"          
#> [3] "EPAgame_off_rank"        "EPAplay_off_rank"       
#> [5] "EPAdrive_off_rank"       "early_down_EPA_off_rank"
```

Not every metric has a rank, so check the three this recipe uses. Rank 1
is the best team in each one: the highest net and offensive EPA per
play, and the fewest EPA per play allowed on defense.

``` r

metrics <- c(
  net_adj_epa = "Net adj. EPA/play",
  EPAplay_off = "Offense EPA/play",
  EPAplay_def = "Defense EPA/play"
)
stopifnot(all(paste0(names(metrics), "_rank") %in% names(summaries)))
```

## The window

Sort by the rank column and take the 11 rows centred on the team. Near
the top or bottom of the table there are not five teams on both sides,
so the window slides instead of shrinking: it stays 11 rows and the
focal team moves off centre.

``` r

neighbours <- function(data, team, metric, k = 5) {
  data <- data[order(data[[paste0(metric, "_rank")]]), ]
  i <- match(team, data$pos_team)
  first <- min(max(i - k, 1), nrow(data) - 2 * k)
  rows <- data[first:(first + 2 * k), ]
  data.frame(
    rank = rows[[paste0(metric, "_rank")]],
    team = rows$pos_team,
    value = rows[[metric]]
  )
}

focal <- "Illinois"
neighbours(summaries, focal, "net_adj_epa")
#>    rank           team      value
#> 1    35  James Madison 0.16519736
#> 2    36            LSU 0.14272182
#> 3    37  Arizona State 0.14052363
#> 4    38        Clemson 0.12818809
#> 5    39     Iowa State 0.12706795
#> 6    40       Illinois 0.12614974
#> 7    41         Kansas 0.11504070
#> 8    42        Houston 0.11272521
#> 9    43 South Carolina 0.10013787
#> 10   44    Wake Forest 0.09663639
#> 11   45           Navy 0.09643831
```

## The table

The rank colors use the whole league as their domain (`1` to the number
of teams), not the 11 rows on show, so a mid-table window reads as
mid-table. The focal team’s name and value are filled with
[`gt_highlight_cells()`](https://sdvplotR.sportsdataverse.org/reference/gt_highlight_cells.md),
which takes a logical mask the same shape as the columns it fills.

``` r

neighbour_table <- function(data, focal_team, metric, label) {
  win <- neighbours(data, focal_team, metric)
  is_focal <- win$team == focal_team
  gt(win) |>
    tab_header(title = label) |>
    gt_sdv_logos(team, league = "cfb", height = 20, include_name = TRUE) |>
    fmt_number(value, decimals = 3) |>
    cols_label(rank = "Rank", team = "Team", value = "Value") |>
    gt_theme_sdv_team(team = focal_team, league = "cfb", density = "compact") |>
    gt_color_ranks(rank, domain = c(1, nrow(data))) |>
    gt_highlight_cells(c(team, value), cbind(is_focal, is_focal), bold = TRUE)
}

neighbour_table(summaries, focal, "net_adj_epa", metrics[["net_adj_epa"]])
```

| Net adj. EPA/play |  |  |
|----|----|----|
| Rank | Team | Value |
| 35 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/58/585459126d87e56750ae902d78b198f63e44b8a6cac5c25b1a6c9483366229f5.png)James Madison | 0.165 |
| 36 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d0/d02e29a9f8824740d848b4a83c574b1c1942ba1cdee61b3ee08611634cc86b46.png)LSU | 0.143 |
| 37 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/12/12740d7f76563f339392d50d215e173925114d2ad48d576263165f3b31052998.png)Arizona State | 0.141 |
| 38 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/20/20abd84754733106d0b91337456ab631597c159620f9fa3db259da526d5b656d.png)Clemson | 0.128 |
| 39 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/8b/8b490fe0621ea18538cf38e2b9c462beff54b26ee4707c54d024547e82e7cd63.png)Iowa State | 0.127 |
| 40 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/62/62c3b65a1ab3e8cad05832d76dd7b3fb695c8220c07f0fe5aa44ef12abcda56c.png)Illinois | 0.126 |
| 41 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/e1/e1daa000b25e45917bfaa93464b8725980c8e3c1a859f1fb51174e9d37aee08b.png)Kansas | 0.115 |
| 42 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d8/d8984a3cc57ea50d3002bb08515942af2be523c4fa404a670515da041261980d.png)Houston | 0.113 |
| 43 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/c9/c9e93c5450038047b77651cc3713964b83147bfd8df1a96d299f1e190aad002c.png)South Carolina | 0.100 |
| 44 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/e3/e307401dc8adf24492175e57a95f242b8943fe0fb3121ca84757095e6825d17a.png)Wake Forest | 0.097 |
| 45 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/82/82eb45dc0f8186430a637f42fc3746ae07fff74ca04fe6ea2099da720864f51d.png)Navy | 0.096 |

## Three metrics side by side

The same function, once per metric, laid out with
[`gt_grid()`](https://sdvplotR.sportsdataverse.org/reference/gt_grid.md).

``` r

tables <- lapply(names(metrics), function(m) {
  neighbour_table(summaries, focal, m, metrics[[m]])
})
gt_grid(
  tables,
  ncol = 3,
  gap = 12,
  title = paste(focal, "and its neighbours"),
  subtitle = "2025 FBS season, five teams either side by rank",
  caption = "Data: cfbfastR::load_espn_cfb_team_summaries()"
)
```

Illinois and its neighbours

2025 FBS season, five teams either side by rank

| Net adj. EPA/play |  |  |
|----|----|----|
| Rank | Team | Value |
| 35 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/58/585459126d87e56750ae902d78b198f63e44b8a6cac5c25b1a6c9483366229f5.png)James Madison | 0.165 |
| 36 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d0/d02e29a9f8824740d848b4a83c574b1c1942ba1cdee61b3ee08611634cc86b46.png)LSU | 0.143 |
| 37 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/12/12740d7f76563f339392d50d215e173925114d2ad48d576263165f3b31052998.png)Arizona State | 0.141 |
| 38 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/20/20abd84754733106d0b91337456ab631597c159620f9fa3db259da526d5b656d.png)Clemson | 0.128 |
| 39 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/8b/8b490fe0621ea18538cf38e2b9c462beff54b26ee4707c54d024547e82e7cd63.png)Iowa State | 0.127 |
| 40 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/62/62c3b65a1ab3e8cad05832d76dd7b3fb695c8220c07f0fe5aa44ef12abcda56c.png)Illinois | 0.126 |
| 41 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/e1/e1daa000b25e45917bfaa93464b8725980c8e3c1a859f1fb51174e9d37aee08b.png)Kansas | 0.115 |
| 42 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d8/d8984a3cc57ea50d3002bb08515942af2be523c4fa404a670515da041261980d.png)Houston | 0.113 |
| 43 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/c9/c9e93c5450038047b77651cc3713964b83147bfd8df1a96d299f1e190aad002c.png)South Carolina | 0.100 |
| 44 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/e3/e307401dc8adf24492175e57a95f242b8943fe0fb3121ca84757095e6825d17a.png)Wake Forest | 0.097 |
| 45 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/82/82eb45dc0f8186430a637f42fc3746ae07fff74ca04fe6ea2099da720864f51d.png)Navy | 0.096 |

| Offense EPA/play |  |  |
|----|----|----|
| Rank | Team | Value |
| 25 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/e5/e56cb7d0d332907b4f0e7fe4f70e98c1841b06f12334811f5054734cb3da27ea.png)Memphis | 0.135 |
| 26 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/55/55800e4867c87bf38281043628d2c0dfadd0bf44632b27a9ab20af27a9a728fb.png)Miami | 0.126 |
| 27 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/fa/fa5c7fb14d5ffa38eaddfeb80161835e60a3d496b57db5e0ebda5e6475226d8a.png)Georgia | 0.121 |
| 28 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/5e/5e75a7a68f9a6403f950f7ddf9c656698fcebcaa5fa16f0890135f2098c18686.png)Rutgers | 0.114 |
| 29 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/f8/f844b98efad3ea95ba434826c6e9f1707487000a0c65c51412e3dc067971433c.png)Eastern Michigan | 0.114 |
| 30 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/62/62c3b65a1ab3e8cad05832d76dd7b3fb695c8220c07f0fe5aa44ef12abcda56c.png)Illinois | 0.111 |
| 31 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/2f/2fbdfa08adebb0be79d920a92b46e7e153e6dff49a4335b93b86a527525f836b.png)Ohio | 0.110 |
| 32 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/bb/bbe36252ce70f54489fbd0a0c0ec27bfdbd4f84d2789fc9906bda5ccd93c7aab.png)Army | 0.110 |
| 33 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/0e/0efa003a56ec95d664b71d799fabe5e927d2ddd23cea90d5bab42df971abd080.png)Penn State | 0.107 |
| 34 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/90/905b2e96ff5a391a789276d4b211134ca295a91bc352d1ba5668c79fbfcc0bbb.png)UAB | 0.103 |
| 35 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/37/37004059b144d56653764501b977eaa58463a70e10a83f7512e91c8b87530f17.png)UTSA | 0.102 |

| Defense EPA/play |  |  |
|----|----|----|
| Rank | Team | Value |
| 96 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/2a/2a7cb32da0408fbd277fa184f3eee42ce983ebab70c8e819abb2865ac440717c.png)Temple | 0.102 |
| 97 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/59/5953d0a7dd1e44d82402467043f2cd63003d74a0dc3bff754cb467ab93104436.png)North Texas | 0.108 |
| 98 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/e9/e99c6598ff920716bf12c731a4b52039c2350d373d2a86d98df4dd592c491d4d.png)Kent State | 0.109 |
| 99 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/18/1854b6d52609c4db7daacc59ce122017c3eabd2e70b9c66deeec297183d4d46b.png)Mississippi State | 0.109 |
| 100 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/0e/0e81afbb4d334e48237c83fd2cea6239871e2f8167def9ce9a836b1e2a325366.png)Texas State | 0.109 |
| 101 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/62/62c3b65a1ab3e8cad05832d76dd7b3fb695c8220c07f0fe5aa44ef12abcda56c.png)Illinois | 0.112 |
| 102 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/b7/b786de17b998fa272d6e02d193d2a84db93b4339975301d825af770d3b2ede5a.png)San José State | 0.112 |
| 103 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/ee/ee51da26e5cdf389cc787c58478f10bb03503832e35f862b4f208d273819d8ec.png)NC State | 0.115 |
| 104 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/e7/e77c7a116c09151929c126691922a76de34689b273f0cf8748097fcbbde087a5.png)California | 0.117 |
| 105 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/c0/c09e5b394cfa5be2f2369c5e63210a12e25943b904d077c6469714ca9f8285e2.png)Nebraska | 0.122 |
| 106 | ![](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/48/487c6f3fbe9c41cf532b6de285f1d35585ee7ca9510e5aa45000d97a1f597e5d.png)App State | 0.123 |

Data: cfbfastR::load_espn_cfb_team_summaries()

## Checking the window

A team more than five places from either end is row 6 of 11. Check it
for every team on all three metrics, then look at the rows the top and
bottom teams land on.

``` r

row_of <- function(team, metric) {
  match(team, neighbours(summaries, team, metric)$team)
}
n <- nrow(summaries)

for (m in names(metrics)) {
  ranks <- summaries[[paste0(m, "_rank")]]
  rows <- vapply(summaries$pos_team, row_of, integer(1), metric = m)
  stopifnot(all(rows[ranks > 5 & ranks <= n - 5] == 6))
}

ranks <- summaries$net_adj_epa_rank
edges <- summaries$pos_team[order(ranks)][c(1:6, (n - 5):n)]
data.frame(
  team = edges,
  rank = ranks[match(edges, summaries$pos_team)],
  row = unname(vapply(edges, row_of, integer(1), metric = "net_adj_epa"))
)
#>             team rank row
#> 1     Notre Dame    1   1
#> 2     Ohio State    2   2
#> 3     Texas Tech    3   3
#> 4        Indiana    4   4
#> 5         Oregon    5   5
#> 6          Miami    6   6
#> 7          Akron  131   6
#> 8       Syracuse  132   7
#> 9     Ball State  133   8
#> 10     Charlotte  134   9
#> 11   Sam Houston  135  10
#> 12 Massachusetts  136  11
```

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
