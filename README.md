
<!-- README.md is generated from README.Rmd. Please edit that file -->

# **sdvplotR** <a href='https://sdvplotR.sportsdataverse.org/'><img alt="sdvplotR hex logo" src="https://raw.githubusercontent.com/sportsdataverse/sdvplotR/main/man/figures/logo.png" align="right" width="25%" min-width="120px"/></a>

<!-- badges: start -->

<!-- [![CRAN version](https://img.shields.io/badge/dynamic/json?style=for-the-badge&color=success&label=CRAN%20version&prefix=v&query=%24.Version&url=https%3A%2F%2Fcrandb.r-pkg.org%2FsdvplotR)](https://CRAN.R-project.org/package=sdvplotR) -->

<!-- [![CRAN downloads](https://img.shields.io/badge/dynamic/json?style=for-the-badge&color=success&label=Downloads&query=%24%5B0%5D.downloads&url=https%3A%2F%2Fcranlogs.r-pkg.org%2Fdownloads%2Ftotal%2F2026-01-01%3Alast-day%2FsdvplotR)](https://CRAN.R-project.org/package=sdvplotR) -->

[![R-universe](https://img.shields.io/badge/dynamic/json?style=for-the-badge&color=success&label=r-universe&prefix=v&query=%24.Version&url=https%3A%2F%2Fsportsdataverse.r-universe.dev%2Fapi%2Fpackages%2FsdvplotR)](https://sportsdataverse.r-universe.dev/sdvplotR)
[![Version-Number](https://img.shields.io/github/r-package/v/sportsdataverse/sdvplotR?label=sdvplotR&logo=R&style=for-the-badge)](https://github.com/sportsdataverse/sdvplotR/)
[![R-CMD-check](https://img.shields.io/github/actions/workflow/status/sportsdataverse/sdvplotR/R-CMD-check.yaml?branch=main&label=R-CMD-Check&logo=R&logoColor=white&style=for-the-badge)](https://github.com/sportsdataverse/sdvplotR/actions/workflows/R-CMD-check.yaml)
[![Codecov](https://img.shields.io/codecov/c/github/sportsdataverse/sdvplotR?logo=codecov&style=for-the-badge)](https://app.codecov.io/gh/sportsdataverse/sdvplotR)
[![pkgdown](https://img.shields.io/github/actions/workflow/status/sportsdataverse/sdvplotR/pkgdown.yaml?branch=main&label=pkgdown&logo=github&style=for-the-badge)](https://github.com/sportsdataverse/sdvplotR/actions/workflows/pkgdown.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg?style=for-the-badge&logo=github)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=for-the-badge)](https://github.com/sportsdataverse/sdvplotR/blob/main/LICENSE.md)
[![Contributors](https://img.shields.io/github/contributors/sportsdataverse/sdvplotR?style=for-the-badge)](https://github.com/sportsdataverse/sdvplotR/graphs/contributors)
[![GitHub stars](https://img.shields.io/github/stars/sportsdataverse/sdvplotR?style=for-the-badge&logo=github)](https://github.com/sportsdataverse/sdvplotR)
[![X
Follow](https://img.shields.io/badge/%40SportsDataverse-blue?logo=x&style=for-the-badge)](https://x.com/SportsDataverse)
[![PyPI
sdvplot](https://img.shields.io/pypi/v/sdvplot?label=PyPI%20sdvplot&logo=pypi&logoColor=white&style=for-the-badge&color=success)](https://pypi.org/project/sdvplot/)
[![npm
sdvplot](https://img.shields.io/npm/v/@sportsdataverse/sdvplot?label=npm%20sdvplot&logo=npm&style=for-the-badge&color=success)](https://www.npmjs.com/package/@sportsdataverse/sdvplot)

<!-- badges: end -->

[**`sdvplotR`**](https://sdvplotR.sportsdataverse.org/) plots sports
team logos, wordmarks, player headshots and team colors across the **94
leagues** of the SportsDataverse team index (`sdv_leagues()`) — NFL,
NBA, WNBA, MLB, NHL, college football, men’s and women’s college
basketball, soccer, junior and minor-league hockey, international
basketball (EuroLeague, Liga ACB, B.League, the CBA, the NBL and more),
European hockey (SHL, Liiga, DEL, Czech Extraliga and more), pro and
college lacrosse, Australian football, rugby league and union, indoor
golf, college volleyball, field hockey and water polo, and others — in
[**`ggplot2`**](https://ggplot2.tidyverse.org/) plots,
[**`gt`**](https://gt.rstudio.com/) tables and
[**`reactable`**](https://glin.github.io/reactable/) tables, and in
interactive [**`plotly`**](https://plotly-r.com/),
[**`ggiraph`**](https://davidgohel.github.io/ggiraph/) and
[**`leaflet`**](https://rstudio.github.io/leaflet/) charts and maps,
with playing surfaces (59 of them: every court, field, rink and sheet,
lacrosse, tennis, volleyball and curling included; the team leagues’
surfaces take a team’s colors) from
[**`sportyR`**](https://sportyR.sportsdataverse.org/). It is built on
[**`ggpath`**](https://mrcaseb.github.io/ggpath/) and unifies the
approach established by [nflplotR](https://nflplotr.nflverse.com/),
[cfbplotR](https://cfbplotR.sportsdataverse.org/),
[nbaplotR](https://mrcaseb.github.io/nbaplotR/) and
[mlbplotR](https://camdenk.github.io/mlbplotR/) behind one `league`
argument.

<img src="https://raw.githubusercontent.com/sportsdataverse/sdvplotR/main/man/figures/README-home.png" alt="Every NFL team's 2023 regular season drawn as its logo, placed by points scored and allowed per game." width="100%" />

Part of the [SportsDataverse](https://sportsdataverse.org/) family of R
packages for sports analytics.

Data freshness and pipeline status for every SportsDataverse dataset:
[sportsdataverse.org/status](https://sportsdataverse.org/status).

## **Installation**

Once on CRAN, install the released version with:

``` r
install.packages("sdvplotR")
```

Install the development version of
[**`sdvplotR`**](https://github.com/sportsdataverse/sdvplotR) from
GitHub with:

``` r
# using the pak package (recommended):
if (!requireNamespace("pak", quietly = TRUE)) {
  install.packages("pak")
}
pak::pak("sportsdataverse/sdvplotR")
```

``` r
# or from R-universe (binary builds):
install.packages("sdvplotR", repos = c("https://sportsdataverse.r-universe.dev", "https://cloud.r-project.org"))
```

### **Python**

The same team colors, logos, wordmarks and headshots are on PyPI as
[**`sdvplot`**](https://pypi.org/project/sdvplot/) (Python 3.10+), with
adapters for matplotlib and seaborn, plotnine, Plotly, Altair, Bokeh,
HoloViews, great\_tables and folium. `sdvplot.great_tables` ports this
package’s table themes, cell styling, legends and image export. Docs:
[sdvplot.sportsdataverse.org](https://sdvplot.sportsdataverse.org/).
Source:
[sportsdataverse/sdvplot](https://github.com/sportsdataverse/sdvplot).

``` sh
pip install sdvplot
```

### **JavaScript / TypeScript**

They are also on npm as
[**`@sportsdataverse/sdvplot`**](https://www.npmjs.com/package/@sportsdataverse/sdvplot),
with Observable Plot, D3, React and chart-library integrations plus shot
charts.
[**`@sportsdataverse/sdvtables`**](https://www.npmjs.com/package/@sportsdataverse/sdvtables)
is the counterpart to the `gt` table helpers. Docs:
[plot.sportsdataverse.org](https://plot.sportsdataverse.org). Source:
[sportsdataverse/sdvplot-js](https://github.com/sportsdataverse/sdvplot-js).

``` sh
npm install @sportsdataverse/sdvplot @sportsdataverse/sdvtables @sportsdataverse/sporty
```

## **Usage**

Every team-aware function takes a `league` argument (`"nfl"`, `"nba"`,
`"wnba"`, `"mlb"`, `"nhl"`, `"cfb"`, `"mbb"`, `"wbb"`, `"soccer"` and
the rest of `sdv_leagues()`). Team identifiers are resolved
automatically: full names, abbreviations from other data providers
(ESPN, nflverse, MLB Stats, nba\_api, NHL, CFBD, NCAA and more) and the
codes of relocated franchises all resolve to the same team.
`sdv_resolve()` shows the id a value resolves to, `sdv_suggest()`
proposes candidates for a typo, and `season` selects the era for codes
that were reused. Pass `id_system` to read values as one provider’s ids
only (`id_system = "kenpom"`, `"fox"`). The [Leagues and
Identifiers](https://sdvplotR.sportsdataverse.org/articles/leagues-and-identifiers.html)
article lists the id systems every league carries, and
[Troubleshooting](https://sdvplotR.sportsdataverse.org/articles/troubleshooting.html)
covers values that do not resolve, missing logos and stale data.

``` r
library(sdvplotR)
library(ggplot2)

# NFL team logos in a grid
df <- data.frame(
  a     = rep(1:8, 4),
  b     = sort(rep(1:4, 8), decreasing = TRUE),
  teams = sdv_teams("nfl")$abbr
)

ggplot(df, aes(x = a, y = b)) +
  geom_sdv_logos(aes(team = teams), league = "nfl", width = 0.075) +
  theme_void()
```

``` r
# Logos as axis labels + team colours as fill
df2 <- data.frame(
  team  = c("KC", "BUF", "SF", "DAL"),
  score = c(42, 38, 35, 30)
)

ggplot(df2, aes(x = team, y = score)) +
  geom_col(aes(fill = team), show.legend = FALSE) +
  scale_fill_sdv(league = "nfl") +
  theme_minimal() +
  theme(axis.text.x = element_sdv_logo(league = "nfl", size = 1))
```

``` r
library(gt)

# Logos inside a gt table, in the SportsDataverse table theme
data.frame(team = c("KC", "BUF", "SF"), wins = c(13, 12, 11)) |>
  gt() |>
  gt_sdv_logos(columns = "team", league = "nfl") |>
  gt_theme_sdv()

# ...or dressed in one team's colors
data.frame(player = c("Patrick Mahomes", "Travis Kelce"), yards = c(4183, 984)) |>
  gt() |>
  gt_theme_sdv_team(team = "KC", league = "nfl")
```

``` r
library(reactable)

# Logos inside a reactable table with team-coloured bars
df3 <- data.frame(team = c("KC", "BUF", "SF"), wins = c(13, 12, 11))

reactable(
  df3,
  columns = list(
    team = colDef(cell = reactable_sdv_logos(league = "nfl"), html = TRUE),
    wins = colDef(style = reactable_sdv_team_color_bar(df3, "team", league = "nfl"))
  )
)
```

``` r
# Interactive: the logo grid again, each logo with a tooltip (ggiraph) ...
p <- ggplot(df, aes(x = a, y = b)) +
  geom_sdv_logos_interactive(aes(team = teams, tooltip = teams, data_id = teams),
    league = "nfl", width = 0.075
  ) +
  theme_void()
ggiraph::girafe(ggobj = p)

# ... or logos on a native plotly chart (addSdvLogoMarkers() does maps)
plotly::plot_ly(df, x = ~a, y = ~b, type = "scatter", mode = "markers", text = ~teams) |>
  add_sdv_logos(df$a, df$b, df$teams, league = "nfl")

# A playing surface painted in a team's colors, ready for shot or play data
sdv_surface("nba", team = "BOS")
# ... or any of 59 surfaces, lacrosse to curling: see the Surfaces cookbook
sdv_surface("nll")
```

The [Interactive Charts
cookbook](https://sdvplotR.sportsdataverse.org/articles/cookbook-interactive.html)
covers `geom_sdv_logos_interactive()` and its wordmark and headshot
siblings, `add_sdv_logos()`, `sdv_axis_logos()` and `sdv_colorway()` for
plotly, and `addSdvLogoMarkers()` for leaflet.

`gt_theme_sdv()` (light or `style = "dark"`) and `gt_theme_sdv_team()`
are the SportsDataverse table themes. The `gt` side also carries the
[gtUtils](https://github.com/andreweatherman/gtUtils) toolkit by Andrew
Weatherman: 18 table themes (`gt_theme_kenpom()`, `gt_theme_savant()`,
`gt_theme_athletic()`, …), color legends, cut lines, significance
notation, outlier flags, faceted grids and `gt_save_crop()` /
`gt_social_crop()` for publishing.

Dark-mode logo variants are available through `variant = "dark"` in the
reactable helpers (`reactable_sdv_logos(variant = "dark")`) and
`sdv_logo_url()`, and `sdv_teams()` exposes the full reference data
(ESPN ids, colors, conference) for every team.

## **Documentation**

The [**`sdvplotR`** documentation
website](https://sdvplotR.sportsdataverse.org/) has the full function
reference and every article; a selection:

🖼️ [**Browse the
gallery**](https://sdvplotR.sportsdataverse.org/articles/gallery.html):
every article by its picture, each linking to the article that draws it.

**Per-sport** (each with companion SportsDataverse package examples):
[NFL](https://sdvplotR.sportsdataverse.org/articles/nfl-viz.html) ·
[CFB](https://sdvplotR.sportsdataverse.org/articles/cfb-viz.html) ·
[NBA](https://sdvplotR.sportsdataverse.org/articles/nba-viz.html) ·
[WNBA](https://sdvplotR.sportsdataverse.org/articles/wnba-viz.html) ·
[MLB](https://sdvplotR.sportsdataverse.org/articles/mlb-viz.html) ·
[NHL](https://sdvplotR.sportsdataverse.org/articles/nhl-viz.html) ·
[MBB](https://sdvplotR.sportsdataverse.org/articles/mbb-viz.html) ·
[WBB](https://sdvplotR.sportsdataverse.org/articles/wbb-viz.html) ·
[Soccer](https://sdvplotR.sportsdataverse.org/articles/soccer-viz.html)

**Cookbooks:** [Getting
Started](https://sdvplotR.sportsdataverse.org/articles/getting-started.html)
· [Social
Posting](https://sdvplotR.sportsdataverse.org/articles/social-posting.html)
· [Leaderboard
Dashboards](https://sdvplotR.sportsdataverse.org/articles/leaderboard-dashboards.html)
· [reactable
Integration](https://sdvplotR.sportsdataverse.org/articles/reactable-integration.html)
·
[Workflows](https://sdvplotR.sportsdataverse.org/articles/workflows.html)
· [Logos in
ggplot2](https://sdvplotR.sportsdataverse.org/articles/cookbook-ggplot-logos.html)
· [Colors and
Themes](https://sdvplotR.sportsdataverse.org/articles/cookbook-colors-themes.html)
· [Interactive: plotly, ggiraph,
leaflet](https://sdvplotR.sportsdataverse.org/articles/cookbook-interactive.html)
· [Surfaces and Shot
Charts](https://sdvplotR.sportsdataverse.org/articles/cookbook-surfaces-shot-charts.html)

**Interactive** (ggiraph, plotly and leaflet; every per-sport and
leaderboard article also ends with an interactive version): [NFL EPA
Scatter](https://sdvplotR.sportsdataverse.org/articles/recipe-nfl-epa-interactive.html)
· [NBA Net
Rating](https://sdvplotR.sportsdataverse.org/articles/recipe-nba-net-rating-interactive.html)
· [NHL Shot
Map](https://sdvplotR.sportsdataverse.org/articles/recipe-nhl-shot-map-interactive.html)
· [MLB Run
Differential](https://sdvplotR.sportsdataverse.org/articles/recipe-mlb-run-differential-interactive.html)
· [CFB Stadium
Map](https://sdvplotR.sportsdataverse.org/articles/recipe-cfb-stadium-map.html)
· [Team Maps with
leaflet](https://sdvplotR.sportsdataverse.org/articles/cookbook-leaflet-maps.html)

**Tables cookbook:** [SportsDataverse Table
Themes](https://sdvplotR.sportsdataverse.org/articles/sdv-table-themes.html)
· [Table Theme
Registry](https://sdvplotR.sportsdataverse.org/articles/articles/table-themes.html)
· [Team Tables with the gt
Toolkit](https://sdvplotR.sportsdataverse.org/articles/gt-toolkit.html)
· [reactable and
reactablefmtr](https://sdvplotR.sportsdataverse.org/articles/cookbook-reactable.html)
· [Saving and Posting
Tables](https://sdvplotR.sportsdataverse.org/articles/saving_tables.html)
· [Tier
Lists](https://sdvplotR.sportsdataverse.org/articles/tier_list.html) and
six more gtUtils recipes

**Recipes:** [NFL EPA
Scatter](https://sdvplotR.sportsdataverse.org/articles/recipe-nfl-epa-scatter.html)
· [Head-to-Head
Card](https://sdvplotR.sportsdataverse.org/articles/recipe-head-to-head-card.html)
· [Rank Bump
Chart](https://sdvplotR.sportsdataverse.org/articles/recipe-rank-bump-chart.html)
· [Rolling
Form](https://sdvplotR.sportsdataverse.org/articles/rolling-form.html)
and eleven more

**Leaderboards:**
[NFL](https://sdvplotR.sportsdataverse.org/articles/leaderboard-nfl-weekly.html)
·
[CFB](https://sdvplotR.sportsdataverse.org/articles/leaderboard-cfb-weekly.html)
·
[NBA](https://sdvplotR.sportsdataverse.org/articles/leaderboard-nba.html)
·
[WNBA](https://sdvplotR.sportsdataverse.org/articles/leaderboard-wnba.html)
·
[MLB](https://sdvplotR.sportsdataverse.org/articles/leaderboard-mlb.html)
·
[NHL](https://sdvplotR.sportsdataverse.org/articles/leaderboard-nhl.html)

**Automation:** [Social Graphics,
Automated](https://sdvplotR.sportsdataverse.org/articles/automation-social.html)

The [articles
index](https://sdvplotR.sportsdataverse.org/articles/index.html) lists
all of them.

See also the [function
reference](https://sdvplotR.sportsdataverse.org/reference/index.html)
and the [NEWS](https://sdvplotR.sportsdataverse.org/news/index.html).

## **Companion packages**

- [**`sportyR`**](https://sportyR.sportsdataverse.org/) draws the playing
  surfaces that `sdvplotR` paints in team colors.
- [**`ggpath`**](https://mrcaseb.github.io/ggpath/) is the image engine
  underneath the logo and headshot layers.
- [**`nflplotR`**](https://nflplotr.nflverse.com/) and
  [**`cfbplotR`**](https://cfbplotR.sportsdataverse.org/) are the
  single-league packages whose conventions `sdvplotR` follows.
- [**`sdvplot`**](https://sdvplot.sportsdataverse.org/) (Python) and
  [**`@sportsdataverse/sdvplot`**](https://plot.sportsdataverse.org)
  (JavaScript / TypeScript) are the twins in other languages.

## **The SportsDataverse**

`sdvplotR` draws the pictures; the companion packages fetch the data.

| Package                                                                                                                                             | Sport / Scope                            |
| --------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------- |
| [**cfbfastR**](https://cfbfastR.sportsdataverse.org/)                                                                                               | College football                         |
| [**hoopR**](https://hoopR.sportsdataverse.org/)                                                                                                     | Men’s basketball (NBA and NCAA)          |
| [**wehoop**](https://wehoop.sportsdataverse.org/)                                                                                                   | Women’s basketball (WNBA and NCAA)       |
| [**fastRhockey**](https://fastRhockey.sportsdataverse.org/)                                                                                         | Hockey (NHL and PWHL)                    |
| [**baseballr**](https://billpetti.github.io/baseballr/)                                                                                             | Baseball (MLB, MiLB, NCAA)               |
| [**nflfastR**](https://github.com/nflverse/nflfastR) · [**nflreadr**](https://nflreadr.nflverse.com/)                                               | NFL play-by-play and data loaders        |
| [**oddsapiR**](https://oddsapiR.sportsdataverse.org/)                                                                                               | Sports betting odds                      |
| [**cfbseedR**](https://cfbseedR.sportsdataverse.org/)                                                                                               | CFB seeding and playoff simulation       |
| [**sportyR**](https://sportyR.sportsdataverse.org/)                                                                                                 | Playing-surface plots                    |
| [**sportsdataverse-R**](https://r.sportsdataverse.org/)                                                                                             | Umbrella R metapackage                   |
| [**sdvplot**](https://sdvplot.sportsdataverse.org/)                                                                                                 | Python plots and tables                  |
| [**@sportsdataverse/sdvplot**](https://plot.sportsdataverse.org) · [**@sportsdataverse/sdvtables**](https://plot.sportsdataverse.org/guides/tables) | JavaScript / TypeScript plots and tables |
| [**sportsdataverse-py**](https://py.sportsdataverse.org/) · [**sportsdataverse.js**](https://js.sportsdataverse.org/)                               | Python and Node.js                       |

See the full ecosystem at
[sportsdataverse.org](https://sportsdataverse.org/).

## **Follow the [SportsDataverse](https://x.com/SportsDataverse) on X and star this repo**

[![X
Follow](https://img.shields.io/badge/%40SportsDataverse-blue?logo=x&style=for-the-badge)](https://x.com/SportsDataverse)

[![GitHub
stars](https://img.shields.io/github/stars/sportsdataverse/sdvplotR.svg?color=eee&logo=github&style=for-the-badge&label=Star%20sdvplotR&maxAge=2592000)](https://github.com/sportsdataverse/sdvplotR)

<a href="https://github.com/sportsdataverse/sdvplotR"> <picture>
<source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/sportsdataverse/sdvplotR/star-history/star-history-dark.svg">
<img alt="Star history of sportsdataverse/sdvplotR" src="https://raw.githubusercontent.com/sportsdataverse/sdvplotR/star-history/star-history.png" width="600">
</picture> </a>

## **Our Authors**

  - [Saiem Gilani](https://x.com/saiemgilani)
    <a href="https://orcid.org/0000-0002-7194-9067" target="orcid.widget" aria-label="ORCID"><img src="https://orcid.org/sites/default/files/images/orcid_16x16.png" alt="ORCID logo" style="width:1em;margin-right:.5em;"/></a><br>
    <a href="https://x.com/saiemgilani" target="_blank"><img src="https://img.shields.io/badge/%40saiemgilani-blue?logo=x&amp;style=for-the-badge" alt="@saiemgilani"/></a>
    <a href="https://github.com/saiemgilani" target="_blank"><img src="https://img.shields.io/github/followers/saiemgilani?color=eee&amp;logo=Github&amp;style=for-the-badge" alt="@saiemgilani"/></a>

  - [Sebastian Carl](https://x.com/mrcaseb) <br>
    <a href="https://x.com/mrcaseb" target="_blank"><img src="https://img.shields.io/badge/%40mrcaseb-blue?logo=x&amp;style=for-the-badge" alt="@mrcaseb"/></a>
    <a href="https://github.com/mrcaseb" target="_blank"><img src="https://img.shields.io/github/followers/mrcaseb?color=eee&amp;logo=Github&amp;style=for-the-badge" alt="@mrcaseb"/></a>

  - [Jared Lee](https://github.com/Kazink36) <br>
    <a href="https://github.com/Kazink36" target="_blank"><img src="https://img.shields.io/github/followers/Kazink36?color=eee&amp;logo=Github&amp;style=for-the-badge" alt="@Kazink36"/></a>

  - [Camden Kay](https://x.com/camdenkay) <br>
    <a href="https://x.com/camdenkay" target="_blank"><img src="https://img.shields.io/badge/%40camdenkay-blue?logo=x&amp;style=for-the-badge" alt="@camdenkay"/></a>
    <a href="https://github.com/camdenk" target="_blank"><img src="https://img.shields.io/github/followers/camdenk?color=eee&amp;logo=Github&amp;style=for-the-badge" alt="@camdenk"/></a>

  - [Andrew Weatherman](https://github.com/andreweatherman) (gtUtils)
    <br>
    <a href="https://github.com/andreweatherman" target="_blank"><img src="https://img.shields.io/github/followers/andreweatherman?color=eee&amp;logo=Github&amp;style=for-the-badge" alt="@andreweatherman"/></a>

<!-- cheatsheet-section -->

## **Cheat sheet**

A printable four-page reference for **sdvplotR**: team logos, colors and
scales in ggplot2, team identity, the plotly, ggiraph and leaflet
integrations, surfaces, and the gt and reactable toolkits, in four color
themes, light and dark.

📄 [**Download the sdvplotR cheat sheet
(PDF)**](https://sportsdataverse.org/cheatsheets/sdvplotR.pdf)

Browse the other SportsDataverse cheat sheets at
[**sportsdataverse.org/cheatsheets**](https://sportsdataverse.org/cheatsheets).

## **Code of Conduct**

Please note that the sdvplotR project is released with a [Contributor
Code of
Conduct](https://sdvplotR.sportsdataverse.org/CODE_OF_CONDUCT.html). By
contributing to this project, you agree to abide by its terms.

## **Citations**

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

## **License**

`sdvplotR` is released under the MIT License; see
[LICENSE.md](https://github.com/sportsdataverse/sdvplotR/blob/main/LICENSE.md).
