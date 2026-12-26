# NFL Weekly Leaderboard

On this page

**Updated 2026-12-26:** the 2026 season through week 16 (228 games).

This page is rebuilt every week with the site. It finds the latest NFL
season with play-by-play, ranks every team by EPA (expected points
added) per play, plots offense against defense, and lists the most
efficient quarterbacks with their headshots: the season to date while
games are being played, the last full regular season in the offseason.
Data: nflverse play-by-play and schedules, read with
[nflreadr](https://nflreadr.nflverse.com).

## Picking the season

The season starts in September, so before then the calendar points at
last season. nflverse publishes a season’s play-by-play file with its
first games; until then
[`nflreadr::load_pbp()`](https://nflreadr.nflverse.com/reference/load_pbp.html)
errors, and the page steps back one season instead of failing. The
status line above comes from the schedule: games still to play mean the
season to date, a played Super Bowl means the offseason.

``` r

library(sdvplotR)
library(dplyr, warn.conflicts = FALSE)
library(ggplot2)
library(gt)

today <- Sys.Date()
# The season starts in September, so before then the calendar points at last season
current <- as.integer(format(today, "%Y")) - (format(today, "%m") < "09")

# A season's regular-season plays, or NULL when nflverse has not published any:
# load_pbp() errors for a season past nflreadr::most_recent_season()
regular_season <- function(season) {
  pbp <- tryCatch(nflreadr::load_pbp(season), error = function(e) NULL)
  if (is.null(pbp)) {
    return(NULL)
  }
  pbp <- filter(pbp, season_type == "REG")
  if (nrow(pbp) == 0) NULL else pbp
}

season <- current
pbp <- regular_season(season)
if (is.null(pbp)) {
  season <- current - 1
  pbp <- regular_season(season)
}
stopifnot(!is.null(pbp))

schedule <- nflreadr::load_schedules(season)
week <- max(pbp$week)
n_games <- n_distinct(pbp$game_id)
unplayed <- sum(schedule$game_type == "REG" & is.na(schedule$result))
super_bowl <- any(schedule$game_type == "SB" & !is.na(schedule$result))
through <- if (unplayed > 0) paste("through week", week) else "final regular season"
status <- if (unplayed > 0) {
  sprintf("the %d season through week %d (%d games).", season, week, n_games)
} else if (!super_bowl) {
  sprintf("the final %d regular season; the playoffs are under way.", season)
} else {
  sprintf(
    "the offseason, so this is the final %d regular season. The %d season starts in September.",
    season, season + 1
  )
}
```

## 1. Power table

Every team’s record and point differential from the schedule, and its
EPA per pass or run play on offense and allowed on defense, from the
play-by-play. Net EPA per play is offense minus defense; the trend
compares each team’s last three games with its season.
[`gt_merge_stack_team_color()`](https://sdvplotR.sportsdataverse.org/reference/gt_merge_stack_team_color.md)
stacks the record under the nickname in team colors,
[`gt_delta()`](https://sdvplotR.sportsdataverse.org/reference/gt_delta.md)
computes the trend, and
[`gt_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_logos.md)
turns the nflverse abbreviations into logos.

``` r

plays <- pbp |>
  filter(pass == 1 | rush == 1, !is.na(epa), !is.na(posteam))
offense <- plays |>
  group_by(game_id, week, team = posteam) |>
  summarise(off = sum(epa), off_n = n(), .groups = "drop")
defense <- plays |>
  group_by(game_id, team = defteam) |>
  summarise(dfn = sum(epa), dfn_n = n(), .groups = "drop")
# a fixed row order: every sum below adds up in the same order each week
per_game <- inner_join(offense, defense, by = c("game_id", "team")) |>
  arrange(team, week)

per_play <- function(games) {
  games |>
    group_by(team) |>
    summarise(
      off_epa = sum(off) / sum(off_n),
      def_epa = sum(dfn) / sum(dfn_n),
      .groups = "drop"
    ) |>
    mutate(net = off_epa - def_epa)
}
last3 <- per_game |>
  group_by(team) |>
  slice_tail(n = 3) |>
  ungroup() |>
  per_play() |>
  select(team, last3 = net)

games <- filter(schedule, game_type == "REG", game_id %in% pbp$game_id)
record <- bind_rows(
  transmute(games, team = home_team, pf = home_score, pa = away_score),
  transmute(games, team = away_team, pf = away_score, pa = home_score)
) |>
  group_by(team) |>
  summarise(
    w = sum(pf > pa), l = sum(pf < pa), t = sum(pf == pa), diff = sum(pf - pa),
    .groups = "drop"
  ) |>
  mutate(record = if_else(t > 0, paste(w, l, t, sep = "-"), paste(w, l, sep = "-")))

nicknames <- nflreadr::load_teams() |>
  select(team = team_abbr, name = team_nick)

power <- per_play(per_game) |>
  inner_join(last3, by = "team") |>
  inner_join(record, by = "team") |>
  inner_join(nicknames, by = "team") |>
  arrange(desc(net), team) |> # the team breaks a tie, so an unchanged week renders the same
  mutate(rank = row_number()) |>
  select(rank, team, name, record, diff, off_epa, def_epa, net, last3)
head(power)
#> # A tibble: 6 × 9
#>    rank team  name     record  diff off_epa def_epa    net    last3
#>   <int> <chr> <chr>    <chr>  <int>   <dbl>   <dbl>  <dbl>    <dbl>
#> 1     1 SF    49ers    13-1     148  0.182  -0.0282 0.211   0.255  
#> 2     2 KC    Chiefs   9-5       99  0.0894 -0.0616 0.151   0.00102
#> 3     3 JAX   Jaguars  10-4     143  0.0453 -0.102  0.147   0.0671 
#> 4     4 BUF   Bills    13-2     119  0.127   0.0359 0.0909  0.0619 
#> 5     5 SEA   Seahawks 10-5     114  0.0321 -0.0586 0.0907  0.166  
#> 6     6 LA    Rams     8-7       52  0.0582 -0.0281 0.0863 -0.0900
```

``` r

good_bad <- c("#c84630", "#f7f7f7", "#2e8b57")
reach <- max(abs(c(power$off_epa, power$def_epa))) # one symmetric scale for both sides

power |>
  gt(id = "nfl-power") |> # a fixed id: gt draws a random one otherwise
  tab_header(
    title = paste("NFL power table,", season),
    subtitle = paste("Ranked by net EPA per play,", through)
  ) |>
  fmt_number(c(off_epa, def_epa, net, last3), decimals = 3, force_sign = TRUE) |>
  fmt_number(diff, decimals = 0, force_sign = TRUE) |>
  data_color(off_epa, palette = good_bad, domain = c(-reach, reach)) |>
  data_color(def_epa, palette = rev(good_bad), domain = c(-reach, reach)) |>
  data_color(net, palette = good_bad, domain = c(-1, 1) * max(abs(power$net))) |>
  tab_spanner("EPA per play", c(off_epa, def_epa, net, last3)) |>
  cols_label(
    rank = "", team = "", name = "Team", diff = "Pt diff",
    off_epa = "Offense", def_epa = "Defense", net = "Net", last3 = "Last 3"
  ) |>
  tab_source_note(paste(
    "Data: nflverse play-by-play via nflreadr. Pass and run plays;",
    "defense is EPA allowed (lower is better). Viz: sdvplotR"
  )) |>
  gt_merge_stack_team_color(name, record, team, league = "nfl") |>
  gt_delta(net, last3, column_label = "Trend", decimals = 3, arrows = TRUE) |>
  gt_sdv_logos(columns = team, league = "nfl", height = 26) |>
  gt_theme_athletic()
```

[TABLE]

`gt_save_crop(table, "nfl-power.png")` renders the same table to a
trimmed PNG, ready to post; see [Saving and Posting
Tables](https://sdvplotR.sportsdataverse.org/articles/saving_tables.md).

## 2. Offense against defense

The same EPA per play as a scatter, one logo per team. The y axis is
reversed so the better defenses sit higher: the top-right corner is
where good teams live. The faint diagonals are lines of equal net EPA
per play, 0.1 apart.

``` r

ggplot(power, aes(x = off_epa, y = def_epa)) +
  geom_abline(slope = 1, intercept = seq(-0.6, 0.6, by = 0.1), colour = "grey88", linewidth = 0.3) +
  geom_hline(yintercept = mean(power$def_epa), linetype = "dashed", colour = "grey55") +
  geom_vline(xintercept = mean(power$off_epa), linetype = "dashed", colour = "grey55") +
  geom_sdv_logos(aes(team = team), league = "nfl", width = 0.06, alpha = 0.9) +
  # logos do not widen the limits, so leave room for the outermost ones
  scale_x_continuous(expand = expansion(mult = 0.07)) +
  scale_y_reverse(expand = expansion(mult = 0.07)) +
  labs(
    title = paste("NFL offense and defense,", season),
    subtitle = paste("EPA per pass or run play,", through),
    x = "Offense: EPA per play",
    y = "Defense: EPA allowed per play (reversed)",
    caption = "Data: nflverse via nflreadr | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank())
```

![Every NFL team's logo placed by offensive EPA per play (horizontal)
and defensive EPA allowed per play (vertical, reversed so better
defenses sit higher), with dashed league-average lines and faint
diagonals of equal net
EPA.](leaderboard-nfl-weekly_files/figure-html/off-def-1.png)

## 3. Quarterback leaderboard

EPA per dropback (passes, sacks and scrambles) for quarterbacks with at
least 15 dropbacks per team game, with completion percentage over
expected (CPOE). The play-by-play’s `id` column is the passer’s GSIS id,
which is what
[`gt_sdv_headshots()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_headshots.md)
takes for the NFL; the season’s rosters, keyed by the same id, give the
full names.

``` r

team_games <- max(count(per_game, team)$n)
qbs <- pbp |>
  filter(qb_dropback == 1, !is.na(qb_epa), !is.na(id)) |>
  arrange(game_id, play_id) |>
  group_by(id) |>
  summarise(
    name = last(name),
    team = last(posteam),
    dropbacks = n(),
    epa = mean(qb_epa),
    cpoe = mean(cpoe, na.rm = TRUE),
    success = mean(success, na.rm = TRUE),
    td = sum(pass_touchdown, na.rm = TRUE),
    int = sum(interception, na.rm = TRUE),
    .groups = "drop"
  ) |>
  filter(dropbacks >= 15 * team_games) |>
  arrange(desc(epa), id) |>
  mutate(rank = row_number(), headshot = id)
full_names <- nflreadr::load_rosters(season) |>
  distinct(id = gsis_id, full_name) |>
  filter(!is.na(id), !duplicated(id))
qbs <- qbs |>
  left_join(full_names, by = "id") |>
  mutate(name = coalesce(full_name, name))
nrow(qbs)
#> [1] 29
```

``` r

qbs |>
  slice_head(n = 16) |>
  select(rank, headshot, name, team, dropbacks, epa, cpoe, success, td, int) |>
  gt(id = "nfl-qbs") |>
  tab_header(
    title = paste("NFL quarterbacks by EPA per dropback,", season),
    subtitle = paste0("Minimum ", 15 * team_games, " dropbacks, ", through)
  ) |>
  fmt_number(epa, decimals = 3, force_sign = TRUE) |>
  fmt_number(cpoe, decimals = 1, force_sign = TRUE) |>
  fmt_percent(success, decimals = 1) |>
  cols_label(
    rank = "", headshot = "", name = "Quarterback", team = "", dropbacks = "Dropbacks",
    epa = "EPA/db", cpoe = "CPOE", success = "Success", td = "TD", int = "INT"
  ) |>
  tab_source_note("Data: nflverse play-by-play via nflreadr | Viz: sdvplotR") |>
  gt_color_pills(
    epa,
    palette = good_bad, domain = c(-1, 1) * max(abs(qbs$epa)), digits = 3, pill_height = 22
  ) |>
  gt_sdv_headshots(columns = headshot, league = "nfl", id_system = "gsis", height = 34) |>
  gt_sdv_logos(columns = team, league = "nfl", height = 22) |>
  gt_theme_sdv()
```

| NFL quarterbacks by EPA per dropback, 2026 |  |  |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|----|----|
| Minimum 225 dropbacks, through week 16 |  |  |  |  |  |  |  |  |  |
|  |  | Quarterback |  | Dropbacks | EPA/db | CPOE | Success | TD | INT |
| 1 | ![Player 00-0037834 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/xs2fyj1sqdgwvt9ihbri.png) | Brock Purdy | ![San Francisco 49ers](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/82/82ae812f6c15718ce5abdd402863e8b4553fa9971e4baa5d45ff585c52948a45.png) | 433 | 0.347 | +6.7 | 58.2% | 32 | 6 |
| 2 | ![Player 00-0034857 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/ynrhq9iv30ysjpwmrfdv.png) | Josh Allen | ![Buffalo Bills](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/79/79b71e2f536ee29f9d23834e89828883af2d95bf6968cbd07a505444229cdd20.png) | 530 | 0.218 | +1.5 | 50.0% | 27 | 14 |
| 3 | ![Player 00-0036442 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/gnnvcgui1cijybukk2w7.png) | Joe Burrow | ![Cincinnati Bengals](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/8e/8e549c0ecac92453140370b2aef3e4a140139b50d16e92507532e8ee49930d4e.png) | 560 | 0.184 | +6.8 | 53.0% | 32 | 8 |
| 4 | ![Player 00-0033106 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/kaicbot8qhzrvddilbtp.png) | Jared Goff | ![Detroit Lions](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/97/9776b567ebab0bd3640165e915d948d8e736e35967dfc19ce62b967cfe7b4eb1.png) | 494 | 0.182 | +1.2 | 51.0% | 24 | 5 |
| 5 | ![Player 00-0033077 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/yvscmqq1qki8zfsemmcd.png) | Dak Prescott | ![Dallas Cowboys](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/f4/f4ea9a2ec7d7d500f08db94c8c6f1b23f75361ffe39c4d4b480a684a511ce61e.png) | 558 | 0.180 | +1.1 | 50.7% | 28 | 9 |
| 6 | ![Player 00-0039851 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/mkauzrg7vo8lfziigsbg.png) | Drake Maye | ![New England Patriots](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/da/dac19aa9a573dcf9075e2422bee3e35a4955b9ab494bb3191ab3bacfd3609729.png) | 324 | 0.176 | +7.0 | 50.6% | 18 | 11 |
| 7 | ![Player 00-0036264 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/thz8stjkbjwddxqnozi5.png) | Jordan Love | ![Green Bay Packers](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/7e/7ea8154cdbff5db84d248f235c1f1c78a1a8b4cb8c14335b5886ec10ee20b00e.png) | 569 | 0.155 | +0.7 | 46.2% | 31 | 12 |
| 8 | ![Player 00-0036971 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/k9uzdernqkx7oquy7dkg.png) | Trevor Lawrence | ![Jacksonville Jaguars](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/15/15cb9a1c77ebfaea885d0d3a34f33dabc4e6a00eb7d5462148fceed641d49397.png) | 439 | 0.154 | +2.1 | 49.2% | 23 | 11 |
| 9 | ![Player 00-0039918 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/h4qs11kutwiw7whekmyt.png) | Caleb Williams | ![Chicago Bears](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/fd/fd7b5a207b9ad443f950b384d43dba6cb367c5737ad50a51a15e3893fa31753b.png) | 443 | 0.146 | +4.4 | 48.1% | 19 | 7 |
| 10 | ![Player 00-0033873 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/wdckwtob1lybvkmxnf7p.png) | Patrick Mahomes | ![Kansas City Chiefs](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/3d/3d77958dc6373768919bb2681cbe1b143f56c07a1f013460def665a5026a7f3d.png) | 513 | 0.136 | −0.1 | 49.3% | 24 | 8 |
| 11 | ![Player 00-0039150 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/vcvhmxvxw2a3armle0af.png) | Bryce Young | ![Carolina Panthers](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/2c/2cebc1bbdcfd89f28c1578b397f440d229d93fa9a30bfa1193cc286482c82298.png) | 546 | 0.124 | +2.5 | 46.0% | 30 | 7 |
| 12 | ![Player 00-0039923 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/eeecyzrxuih3pv2sywvx.png) | J.J. McCarthy | ![New York Giants](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/62/62e361850e7ba3a50dfd09cbb38429e994d1c23b0f999c74421f10e37c7067e7.png) | 279 | 0.104 | −2.1 | 41.6% | 8 | 6 |
| 13 | ![Player 00-0029604 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/flrd5rbq2tiqee9qoddi.png) | Kirk Cousins | ![Minnesota Vikings](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/72/72759956b149bc1c9496ea6ebb9a6ae34093dfed371cc6abb425c13f14f53448.png) | 572 | 0.092 | +1.0 | 48.4% | 28 | 16 |
| 14 | ![Player 00-0039163 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/tt4zrtxlhifaljhj0rn7.png) | C.J. Stroud | ![Houston Texans](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/54/54b0fe559761860e4953851c197d995b2f9c0c4e278164edda7b608ffd64f39b.png) | 604 | 0.085 | +0.4 | 44.5% | 29 | 8 |
| 15 | ![Player 00-0030565 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/q8wfqvmy7cwxdi35dtby.png) | Geno Smith | ![New York Jets](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/5d/5de8d029f3602c97ffe02bd636eb2630e55d019d1a37cf819d3b9e39a219487b.png) | 448 | 0.072 | +3.3 | 46.0% | 19 | 4 |
| 16 | ![Player 00-0026498 headshot](https://static.www.nfl.com/image/upload/t_headshot_desktop/f_auto/league/jwpkjfrkzufdyh8u1mg7.png) | Matthew Stafford | ![Los Angeles Rams](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/e2/e289b738a5e1259cccea921bee02eec881d35b4241761a8c4e12fe5964cab75c.png) | 547 | 0.068 | +0.4 | 48.3% | 22 | 15 |
| Data: nflverse play-by-play via nflreadr \| Viz: sdvplotR |  |  |  |  |  |  |  |  |  |

The same quarterbacks on the two axes, each drawn as his headshot. Up
and to the right is efficient and accurate.

``` r

ggplot(qbs, aes(x = cpoe, y = epa)) +
  geom_hline(yintercept = mean(qbs$epa), linetype = "dashed", colour = "grey55") +
  geom_vline(xintercept = mean(qbs$cpoe), linetype = "dashed", colour = "grey55") +
  geom_sdv_headshots(aes(player_id = id), league = "nfl", id_system = "gsis", height = 0.08) +
  ggrepel::geom_text_repel(
    aes(label = sub("^\\S+\\s+", "", name)), # the last name
    size = 3, colour = "grey25", point.size = 13, box.padding = 0.35,
    min.segment.length = 0, segment.colour = "grey70", max.overlaps = Inf,
    seed = 2026 # a seed: the same layout each week
  ) +
  labs(
    title = paste("NFL quarterbacks,", season),
    subtitle = paste0("EPA per dropback against CPOE, minimum ", 15 * team_games, " dropbacks, ", through),
    x = "Completion percentage over expected",
    y = "EPA per dropback",
    caption = "Data: nflverse via nflreadr | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank())
```

![Every qualifying NFL quarterback's headshot placed by completion
percentage over expected (horizontal) and EPA per dropback (vertical),
with dashed lines at the averages of the
group.](leaderboard-nfl-weekly_files/figure-html/qb-chart-1.png)

## 4. Interactive version

The offense-against-defense chart from section 2 as a plotly chart:
hover a logo for the team’s record, EPA and rank, and drag a box to zoom
into a crowded corner. A transparent marker trace carries the hover
text, and
[`add_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/add_sdv_logos.md)
puts the logos on as layout images, in data units. plotly sizes its axes
from the markers only, so the ranges get a margin for the logos, and a
range given high-to-low reverses the defense axis.

``` r

pad <- function(v) range(v) + c(-1, 1) * 0.08 * diff(range(v))
plotly::plot_ly(
  power, x = ~off_epa, y = ~def_epa, type = "scatter", mode = "markers",
  marker = list(size = 24, opacity = 0), hoverinfo = "text",
  text = ~sprintf(
    "%s (%s), rank %d<br>Offense %+.3f, defense %+.3f<br>Net %+.3f per play",
    name, record, rank, off_epa, def_epa, net
  )
) |>
  plotly::layout(
    title = list(text = paste("NFL offense and defense,", season, through), x = 0.02),
    xaxis = list(title = "Offense: EPA per play", range = pad(power$off_epa)),
    yaxis = list(title = "Defense: EPA allowed per play (reversed)", range = rev(pad(power$def_epa)))
  ) |>
  add_sdv_logos(power$off_epa, power$def_epa, power$team, "nfl", size = 0.07)
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
```

More recipes like this one, in plotly, ggiraph, leaflet and reactable,
are in [Interactive
charts](https://sdvplotR.sportsdataverse.org/articles/cookbook-interactive.md).

## Related

- [Leaderboard
  Dashboards](https://sdvplotR.sportsdataverse.org/articles/leaderboard-dashboards.md)
  for layout patterns.
- [College football
  weekly](https://sdvplotR.sportsdataverse.org/articles/leaderboard-cfb-weekly.md),
  and the
  [NBA](https://sdvplotR.sportsdataverse.org/articles/leaderboard-nba.md),
  [WNBA](https://sdvplotR.sportsdataverse.org/articles/leaderboard-wnba.md),
  [MLB](https://sdvplotR.sportsdataverse.org/articles/leaderboard-mlb.md)
  and
  [NHL](https://sdvplotR.sportsdataverse.org/articles/leaderboard-nhl.md)
  leaderboards.
- [Social graphics,
  automated](https://sdvplotR.sportsdataverse.org/articles/automation-social.md)
  posts tables like these on a schedule.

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
