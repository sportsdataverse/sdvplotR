# ggplot2 Layer for Visualizing Player Headshots

This geom is used to plot player headshots instead of points in a
ggplot. It requires x, y aesthetics as well as a valid player
identifier: an ESPN athlete ID by default
([`sdv_headshot_url()`](https://sdvplotR.sportsdataverse.org/reference/sdv_headshot_url.md)
lists which leagues take which IDs). Set `id_system` to plot IDs from
another source (nflverse's gsis IDs, the league's own player IDs, or a
provider's such as Fox, Yahoo or stats.ncaa.org, drawn as the ESPN
athlete's headshot). A team's ESPN athlete IDs come with its roster:
[`hoopR::espn_mbb_team_roster()`](https://hoopR.sportsdataverse.org/reference/espn_mbb_team.html)
and `espn_nba_team_roster()`,
[`wehoop::espn_wbb_team_roster()`](https://wehoop.sportsdataverse.org/reference/espn_wbb_team.html)
and `espn_wnba_team_roster()`, and
[`cfbfastR::espn_cfb_team_roster()`](https://cfbfastR.sportsdataverse.org/reference/espn_cfb_team_roster.html)
each return an `athlete_id` column.

## Usage

``` r
geom_sdv_headshots(
  mapping = NULL,
  data = NULL,
  stat = "identity",
  position = "identity",
  ...,
  league,
  id_system = "espn",
  clip = "none",
  ring_width = 0.03,
  na.rm = FALSE,
  show.legend = FALSE,
  inherit.aes = TRUE
)

GeomSDVheadshot
```

## Arguments

- mapping:

  Set of aesthetic mappings created by
  [`aes()`](https://ggplot2.tidyverse.org/reference/aes.html). If
  specified and `inherit.aes = TRUE` (the default), it is combined with
  the default mapping at the top level of the plot. You must supply
  `mapping` if there is no plot mapping.

- data:

  The data to be displayed in this layer. There are three options:

  If `NULL`, the default, the data is inherited from the plot data as
  specified in the call to
  [`ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html).

  A `data.frame`, or other object, will override the plot data. All
  objects will be fortified to produce a data frame. See
  [`fortify()`](https://ggplot2.tidyverse.org/reference/fortify.html)
  for which variables will be created.

  A `function` will be called with a single argument, the plot data. The
  return value must be a `data.frame`, and will be used as the layer
  data. A `function` can be created from a `formula` (e.g.
  `~ head(.x, 10)`).

- stat:

  The statistical transformation to use on the data for this layer. When
  using a `geom_*()` function to construct a layer, the `stat` argument
  can be used to override the default coupling between geoms and stats.
  The `stat` argument accepts the following:

  - A `Stat` ggproto subclass, for example `StatCount`.

  - A string naming the stat. To give the stat as a string, strip the
    function name of the `stat_` prefix. For example, to use
    [`stat_count()`](https://ggplot2.tidyverse.org/reference/geom_bar.html),
    give the stat as `"count"`.

  - For more information and other ways to specify the stat, see the
    [layer
    stat](https://ggplot2.tidyverse.org/reference/layer_stats.html)
    documentation.

- position:

  A position adjustment to use on the data for this layer. This can be
  used in various ways, including to prevent overplotting and improving
  the display. The `position` argument accepts the following:

  - The result of calling a position function, such as
    [`position_jitter()`](https://ggplot2.tidyverse.org/reference/position_jitter.html).
    This method allows for passing extra arguments to the position.

  - A string naming the position adjustment. To give the position as a
    string, strip the function name of the `position_` prefix. For
    example, to use
    [`position_jitter()`](https://ggplot2.tidyverse.org/reference/position_jitter.html),
    give the position as `"jitter"`.

  - For more information and other ways to specify the position, see the
    [layer
    position](https://ggplot2.tidyverse.org/reference/layer_positions.html)
    documentation.

- ...:

  Other arguments passed on to
  [`layer()`](https://ggplot2.tidyverse.org/reference/layer.html)'s
  `params` argument. These arguments broadly fall into one of 4
  categories below. Notably, further arguments to the `position`
  argument, or aesthetics that are required can *not* be passed through
  `...`. Unknown arguments that are not part of the 4 categories below
  are ignored.

  - Static aesthetics that are not mapped to a scale, but are at a fixed
    value and apply to the layer as a whole. For example,
    `colour = "red"` or `linewidth = 3`. The geom's documentation has an
    **Aesthetics** section that lists the available options. The
    'required' aesthetics cannot be passed on to the `params`. Please
    note that while passing unmapped aesthetics as vectors is
    technically possible, the order and required length is not
    guaranteed to be parallel to the input data.

  - When constructing a layer using a `stat_*()` function, the `...`
    argument can be used to pass on parameters to the `geom` part of the
    layer. An example of this is
    `stat_density(geom = "area", outline.type = "both")`. The geom's
    documentation lists which parameters it can accept.

  - Inversely, when constructing a layer using a `geom_*()` function,
    the `...` argument can be used to pass on parameters to the `stat`
    part of the layer. An example of this is
    `geom_area(stat = "density", adjust = 0.5)`. The stat's
    documentation lists which parameters it can accept.

  - The `key_glyph` argument of
    [`layer()`](https://ggplot2.tidyverse.org/reference/layer.html) may
    also be passed on through `...`. This can be one of the functions
    described as [key
    glyphs](https://ggplot2.tidyverse.org/reference/draw_key.html), to
    change the display of the layer in the legend.

- league:

  A league key from
  [`sdv_leagues()`](https://sdvplotR.sportsdataverse.org/reference/sdv_leagues.md).
  Required: one abbreviation means different teams in different leagues.

- id_system:

  `"espn"` (ESPN athlete ids; the default, for every league with ESPN
  headshots), `"gsis"` (nflverse's NFL gsis ids, such as `"00-0033873"`,
  read through a published map), `"league"` (the league's own player
  id), or another provider's player id, drawn as the ESPN athlete's
  headshot: `"fox"`, `"yahoo"`, `"cbs"`, `"kenpom"`, `"ncaa"`
  (stats.ncaa.org), `"nba_stats"` or `"wnba_stats"`. The details of
  [`sdv_headshot_url()`](https://sdvplotR.sportsdataverse.org/reference/sdv_headshot_url.md)
  list which leagues take which.

- clip:

  `"none"` (the default) draws the photo as it is. `"circle"` clips it
  to a circle whose diameter is the `height` aesthetic, framed as
  sdvplot-js frames it: the head fills the circle and its edge cuts the
  shoulders.

- ring_width:

  With `clip = "circle"` and a `fill`: the ring's width as a fraction of
  the circle's diameter, in \[0, 0.5). 0 draws no ring.

- na.rm:

  If `FALSE`, the default, missing values are removed with a warning. If
  `TRUE`, missing values are silently removed.

- show.legend:

  logical. Should this layer be included in the legends? `NA`, the
  default, includes if any aesthetics are mapped. `FALSE` never
  includes, and `TRUE` always includes. It can also be a named logical
  vector to finely select the aesthetics to display. To include legend
  keys for all levels, even when no data exists, use `TRUE`. If `NA`,
  all levels are shown in legend, but unobserved levels are omitted.

- inherit.aes:

  If `FALSE`, overrides the default aesthetics, rather than combining
  with them. This is most useful for helper functions that define both
  data and aesthetics and shouldn't inherit behaviour from the default
  plot specification, e.g.
  [`annotation_borders()`](https://ggplot2.tidyverse.org/reference/annotation_borders.html).

## Value

A ggplot2 layer.

## Details

With `clip = "circle"`, the `fill` aesthetic colors each player's
circle: a light tint of it behind the photo and a ring of it around the
edge. Map it to the team with
[`scale_fill_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md)
for team colors, or leave it unset for the photo alone.

ESPN and league IDs are plain digits, so a mismatch draws the wrong
player or no image rather than an error. The NBA, WNBA, MLB and NHL CDNs
draw a silhouette for an unknown ID (ESPN and HockeyTech answer 404, and
the geom skips that player with a warning), and the NBA and WNBA CDNs
refuse requests from datacenter IPs, so a plot drawn on CI or a server
can come back without those headshots.

## Aesthetics

`geom_sdv_headshots()` understands the following aesthetics (required
aesthetics are in bold):

- **x**:

  \- The x-coordinate.

- **y**:

  \- The y-coordinate.

- **player_id**:

  \- The player's ID: ESPN athlete ID, or as `id_system` says.

- `alpha = NULL`:

  \- The alpha channel.

- `colour = NULL`:

  \- The image will be colorized with this colour. Use `"b/w"` for black
  and white.

- `fill = NA`:

  \- With `clip = "circle"`, the color of the disc behind the photo and
  the ring around it.

- `angle = 0`:

  \- The angle of the image.

- `hjust = 0.5`:

  \- The horizontal adjustment.

- `vjust = 0.5`:

  \- The vertical adjustment.

- `width = 1.0`:

  \- The desired width in `npc`.

- `height = 1.0`:

  \- The desired height in `npc`.

## Examples

``` r
# \donttest{
library(sdvplotR)
library(ggplot2)

df <- data.frame(
  a = 1:3,
  b = 3:1,
  player_id = c("3139477", "12483", "3917315"),
  player_name = c("P.Mahomes", "M.Stafford", "K.Murray")
)

ggplot(df, aes(x = a, y = b)) +
  geom_sdv_headshots(aes(player_id = player_id), league = "nfl", height = 0.2) +
  geom_label(aes(label = player_name), nudge_y = -0.35, alpha = 0.5) +
  coord_cartesian(xlim = c(0.5, 3.5), ylim = c(0.5, 3.5)) +
  theme_void()


# round photos, ringed in the team's color
df$team <- c("KC", "LA", "ARI")
ggplot(df, aes(x = a, y = b)) +
  geom_sdv_headshots(aes(player_id = player_id, fill = team),
    league = "nfl", height = 0.25, clip = "circle"
  ) +
  scale_fill_sdv(league = "nfl") +
  coord_cartesian(xlim = c(0.5, 3.5), ylim = c(0.5, 3.5))

# }
```
