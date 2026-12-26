# International Basketball Visualizations

On this page

Twenty-two leagues, from the EuroLeague to Japan’s W.League:

- the EuroLeague’s point differential in team colors;
- the B.League’s final standings;
- the top of the EuroLeague, Liga ACB, the ABA League, the KBL and the
  B.League side by side;
- Liga ACB’s offense against defense;
- the 2025-26 records of twelve more leagues in one figure;
- scoring in Australia’s NBL, with ESPN’s team ids;
- the East Asia Super League’s pools;
- logos for the leagues whose data services refuse scripts;
- two recipes: whether a good start in the EuroLeague is real, checked
  on nine seasons, and which league is the most balanced.

The standings come from [hoopR](https://hoopR.sportsdataverse.org),
which reads each league’s own data service. The team ids those services
return are the ids sdvplotR’s team index keys these leagues by. So the
logos and colors join with no name matching. [Leagues and
Identifiers](https://sdvplotR.sportsdataverse.org/articles/leagues-and-identifiers.md)
lists what each league’s `team_id` is.

``` r

library(sdvplotR)
library(ggplot2)
library(dplyr)
library(gt)
```

## Load the season

``` r

# the 2025-26 final regular-season standings of each league
euroleague <- hoopR::euroleague_standings(competition_code = "E", season_code = "E2025", round = 38) |>
  select(position, club_code, club_name, games_won, games_lost, points_for, points_against, points_difference)
acb <- hoopR::acb_standings(season = 2026) |> # season is the END year (2026 = 2025-26)
  filter(season == 2026) |>
  select(position, club_id, team, wins, losses, points_for, points_against)
aba <- hoopR::aba_standings(season = 2026) |>
  filter(table == "Regular Season 2025/26") |>
  select(rank, team_id, team_name, wins, losses, point_diff)
kbl <- hoopR::kbl_standings(season = 2026) |>
  filter(season == 2026) |>
  select(rank, team_code, team_name, wins, losses, win_rate)
bleague <- hoopR::bleague_standings(season = 2026, tab = 1) |>
  filter(section_en %in% c("East", "West")) |>
  select(conference = section_en, rank, team_id, team, wins, losses, win_pct, games_behind, point_diff)
```

These calls are read from a snapshot taken on November 26, 2026 (hoopR
3.2.0), because the leagues’ data services are not called when this site
is built. `data-raw/article_fixtures.R` takes it with the same code.

Each league’s id column is already the index’s `team_id`. Converting it
to character once gives every join and scale the same type.
[`sdv_resolve()`](https://sdvplotR.sportsdataverse.org/reference/sdv_resolve.md)
with `id_system = "team_id"` confirms that every id is in the index
(`TRUE` for each league):

``` r

# the EuroLeague's points_difference comes as text ("+262"): recompute it
euroleague <- mutate(euroleague, team = club_code, points_difference = points_for - points_against)
acb <- mutate(acb, team_id = as.character(club_id))
aba <- mutate(aba, team_id = as.character(team_id))
kbl <- mutate(kbl, team_id = as.character(team_code))
bleague <- mutate(bleague, team_id = as.character(team_id))

c(
  euroleague = !anyNA(sdv_resolve(euroleague$team, "euroleague", id_system = "team_id")),
  acb = !anyNA(sdv_resolve(acb$team_id, "acb", id_system = "team_id")),
  aba = !anyNA(sdv_resolve(aba$team_id, "aba", id_system = "team_id")),
  kbl = !anyNA(sdv_resolve(kbl$team_id, "kbl", id_system = "team_id")),
  bleague = !anyNA(sdv_resolve(bleague$team_id, "bleague", id_system = "team_id"))
)
#> euroleague        acb        aba        kbl    bleague 
#>       TRUE       TRUE       TRUE       TRUE       TRUE

caption <- "Data: league data services via hoopR | Viz: sdvplotR"
```

## 1. EuroLeague point differential in team colors

Bars in each club’s color from
[`scale_fill_sdv()`](https://sdvplotR.sportsdataverse.org/reference/scale_sdv.md),
with its crest at the end of the bar from
[`geom_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_logos.md).
The colors are the index’s logo colors, as in every other league.

``` r

diff <- euroleague |>
  arrange(desc(points_difference), team) |>
  mutate(
    team = factor(team, levels = team),
    logo_y = points_difference + if_else(points_difference >= 0, 22, -22)
  )

ggplot(diff, aes(team, points_difference)) +
  geom_col(aes(fill = team), width = 0.75) +
  geom_hline(yintercept = 0, colour = "grey20", linewidth = 0.4) +
  geom_sdv_logos(aes(y = logo_y, team = team), league = "euroleague", width = 0.04) +
  scale_fill_sdv(league = "euroleague") +
  labs(
    title = "EuroLeague point differential, 2025-26",
    subtitle = "Regular season, 38 games: points scored minus points allowed",
    x = NULL,
    y = "Point differential",
    caption = caption
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    axis.text.x = element_blank(),
    panel.grid.major.x = element_blank(),
    plot.title = element_text(face = "bold")
  )
```

![Bar chart of the 20 EuroLeague clubs' 2025-26 regular-season point
differential, sorted from best to worst, each bar in its club's color
with the club crest at the end of the
bar.](intl-basketball-viz_files/figure-html/team-performance-1.png)

## 2. B.League standings by conference

A gt table grouped by conference, with
[`gt_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/gt_sdv_logos.md)
for the logos. The team names are the B.League’s own full club names, in
Japanese. The index’s B.League names are the short ones (`"A千葉"`), so
this table joins on `team_id`, not on the name.

``` r

bleague |>
  mutate(logo = team_id) |>
  arrange(conference, rank) |>
  select(conference, rank, logo, team, wins, losses, win_pct, games_behind, point_diff) |>
  gt(groupname_col = "conference") |>
  gt_sdv_logos(columns = "logo", league = "bleague", height = 24) |>
  fmt_number(columns = win_pct, decimals = 3) |>
  cols_align(align = "left", columns = team) |>
  cols_label(
    rank = "", logo = "", team = "Team", wins = "W", losses = "L", win_pct = "PCT",
    games_behind = "GB", point_diff = "DIFF"
  ) |>
  tab_header(
    title = "B.League standings, 2025-26",
    subtitle = "B1, final regular season (60 games), by conference"
  ) |>
  tab_source_note(caption) |>
  gt_theme_athletic()
```

| B.League standings, 2025-26 |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| B1, final regular season (60 games), by conference |  |  |  |  |  |  |  |
|  |  | Team | W | L | PCT | GB | DIFF |
| East |  |  |  |  |  |  |  |
| 1 | ![宇都宮](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/57/575acad8d534a8cc4e5ccf54c7fef8fd03e843545e50fb0515acd0fd55b95c2a.png) | 宇都宮ブレックス | 45 | 15 | 0.750 | NA | 329 |
| 2 | ![千葉J](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/6f/6fdba0858ce639dc501246274f7854ff22d59a5789784be9782926f14b8d0f07.png) | 千葉ジェッツ | 42 | 18 | 0.700 | 3 | 450 |
| 3 | ![群馬](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/9c/9c5c0d4096575141baa7f773d915b5706211e4878b07cd3e13d91176a49eb00e.png) | 群馬クレインサンダーズ | 42 | 18 | 0.700 | 3 | 609 |
| 4 | ![A東京](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/52/52d2480c36d1ffa0ce19c920536093203c64d8298bf66ab3eedc3e005c9d34d4.png) | アルバルク東京 | 41 | 19 | 0.683 | 4 | 237 |
| 5 | ![北海道](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/4b/4b32dfc366ba46b790014b13b8e132126962723f2c998ea9b686810561e1e47b.png) | レバンガ北海道 | 37 | 23 | 0.617 | 8 | 94 |
| 6 | ![仙台](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/f3/f389747b10b02f38b7a3af0fc4c57449f8fa0ca1f6c7594e9c3cc12111d51646.png) | 仙台89ERS | 35 | 25 | 0.583 | 10 | 177 |
| 7 | ![横浜BC](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/49/49bfe2a51d84f051b69bd2e76d77b72bf01151a8b821fba5d5c27204e1e1d521.png) | 横浜ビー・コルセアーズ | 26 | 34 | 0.433 | 19 | -141 |
| 8 | ![東京SR](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/bb/bbbd4582780eeff2d29ee812c419c8909c2c829d20e4db5bd96326b1f1659467.png) | サンロッカーズ渋谷 | 25 | 35 | 0.417 | 20 | -219 |
| 9 | ![越谷](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/1f/1f8cc31296d3d456f9c18d6e50f4841814a88ddb5a554c8d923b33d03ecd23c6.png) | 越谷アルファーズ | 21 | 39 | 0.350 | 24 | -383 |
| 10 | ![茨城](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/be/be4c0a9266bd35c2e375bed43bd4ae1ae08c36b5066b9b47de0157b8a3ede3d5.png) | 茨城ロボッツ | 19 | 41 | 0.317 | 26 | -311 |
| 11 | ![A千葉](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/ad/adfa9f2630941d270225f4298602a08c0514fe0875fd361b889909541f2cba19.png) | アルティーリ千葉 | 19 | 41 | 0.317 | 26 | -317 |
| 12 | ![川崎](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/7e/7e16fcbb0d3b22a47d9262826e6a938dd589abb6d5014cdd19656db0ec8b0f85.png) | 川崎ブレイブサンダース | 16 | 44 | 0.267 | 29 | -488 |
| 13 | ![秋田](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/2d/2d46da53778d1096f0584920bd6068bdbaa14502f4e590436b75b57cff407105.png) | 秋田ノーザンハピネッツ | 10 | 50 | 0.167 | 35 | -736 |
| West |  |  |  |  |  |  |  |
| 1 | ![長崎](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/88/882e50a5cee19aa5e2dcbacd8cd3ce6749bbc77758e8a2234df8f5ae0159261d.png) | 長崎ヴェルカ | 47 | 13 | 0.783 | NA | 690 |
| 2 | ![三河](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/5d/5d78aac583382ab628fb04ce404735f79d980931fa59234bcc8ded6e25013a53.png) | シーホース三河 | 43 | 17 | 0.717 | 4 | 360 |
| 3 | ![琉球](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/d6/d6c70f42bedadffaa06b5af24a50a0b3dd9126c2d219d0c89d5f7f5cb3416831.png) | 琉球ゴールデンキングス | 42 | 18 | 0.700 | 5 | 429 |
| 4 | ![名古屋D](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/8f/8feafa6b0e0dc2edc13d2d5f8b45b0317bf19d6f9e275385b7cdf36bbf45afb8.png) | 名古屋ダイヤモンドドルフィンズ | 41 | 19 | 0.683 | 6 | 471 |
| 5 | ![三遠](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/3e/3e744ae53f8f7f8c774f074bf321f7c577e173dce6c68f81c6da2cac746de994.png) | 三遠ネオフェニックス | 36 | 24 | 0.600 | 11 | 166 |
| 6 | ![佐賀](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/91/91a4139c82f40c71f3fbe1dff0e2339f92d1e6cc72b0061a15a49d1f0d1321e3.png) | 佐賀バルーナーズ | 32 | 28 | 0.533 | 15 | 35 |
| 7 | ![広島](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/17/1762bf806d8bf0335ffeb12040abd358553d1810e8dfd981612db7e5461961e4.png) | 広島ドラゴンフライズ | 31 | 29 | 0.517 | 16 | 116 |
| 8 | ![島根](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/15/1568110aef1d2cb506d2b53efe2ae22fe44e9e7d0d8df28310f0c53a39258222.png) | 島根スサノオマジック | 28 | 32 | 0.467 | 19 | -98 |
| 9 | ![大阪](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/06/063471e938e093a3d3c5a88083c8fee2a4a251c889b5781f53518408b4fced96.png) | 大阪エヴェッサ | 23 | 37 | 0.383 | 24 | -120 |
| 10 | ![滋賀](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/c9/c901f30979433254a347b4ed8402ff8f215485478e4dfaf8527195e45786e2c5.png) | 滋賀レイクス | 23 | 37 | 0.383 | 24 | -278 |
| 11 | ![京都](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/b4/b4f76db54240bee73f2275a8759058773560b68125ec59d22426a7239024e78c.png) | 京都ハンナリーズ | 20 | 40 | 0.333 | 27 | -395 |
| 12 | ![富山](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/75/75b3dea3c6bef1ee6026a2b44fa649614b18a397ce08e5e3ff51c52b7a2801b6.png) | 富山グラウジーズ | 18 | 42 | 0.300 | 29 | -406 |
| 13 | ![FE名古屋](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/67/678fbddf64075ade1b42ae79ce7f81bdb2336beedbf356ae7e2fd5c4870151d5.png) | ファイティングイーグルス名古屋 | 18 | 42 | 0.300 | 29 | -271 |
| Data: league data services via hoopR \| Viz: sdvplotR |  |  |  |  |  |  |  |

## 3. Five leagues, side by side

Each league’s top six by winning percentage, one panel per league. The
ABA League’s regular season is two groups of nine, so its top six comes
from both groups. The bars carry
[`geom_sdv_logos()`](https://sdvplotR.sportsdataverse.org/reference/geom_sdv_logos.md),
which takes one league per layer, so the chart adds one layer for each
league.

``` r

league_names <- c(
  euroleague = "EuroLeague", acb = "Liga ACB", aba = "ABA League", kbl = "KBL", bleague = "B.League"
)
top_five <- bind_rows(
  transmute(euroleague, league = "euroleague", team = as.character(team), wins = games_won, losses = games_lost),
  transmute(acb, league = "acb", team = team_id, wins, losses),
  transmute(aba, league = "aba", team = team_id, wins, losses),
  transmute(kbl, league = "kbl", team = team_id, wins, losses),
  transmute(bleague, league = "bleague", team = team_id, wins, losses)
)
top6 <- top_five |>
  mutate(pct = wins / (wins + losses)) |>
  group_by(league) |>
  slice_max(pct, n = 6, with_ties = FALSE) |>
  mutate(place = row_number()) |>
  ungroup() |>
  mutate(label = factor(league_names[league], levels = league_names))

layers <- lapply(split(top6, top6$league), function(d) {
  geom_sdv_logos(aes(x = place, y = pct + 0.07, team = team), data = d, league = d$league[1], width = 0.13)
})

ggplot(top6, aes(place, pct)) +
  geom_col(fill = "grey80", width = 0.7) +
  layers +
  facet_wrap(~label, nrow = 1) +
  scale_x_continuous(breaks = 1:6) +
  scale_y_continuous(labels = scales::label_percent(), limits = c(0, 1.05), breaks = seq(0, 1, 0.25)) +
  labs(
    title = "The top of five leagues, 2025-26",
    subtitle = "Each league's six best regular-season records",
    x = "Place",
    y = "Winning percentage",
    caption = caption
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    strip.text = element_text(face = "bold"),
    plot.title = element_text(face = "bold")
  )
```

![Five panels of bar charts, one each for the EuroLeague, Liga ACB, the
ABA League, the KBL and the B.League, each showing the six best 2025-26
regular-season winning percentages with the team logo on top of each
bar.](intl-basketball-viz_files/figure-html/five-leagues-1.png)

## 4. Liga ACB: offense against defense

Points scored and allowed per game, with each club’s logo and the league
averages from
[`geom_mean_lines()`](https://mrcaseb.github.io/ggpath/reference/geom_lines.html).
The y axis is reversed, so the best teams sit top right.

``` r

acb_rates <- acb |>
  mutate(
    games = wins + losses,
    ppg = points_for / games,
    opp_ppg = points_against / games
  )

ggplot(acb_rates, aes(ppg, opp_ppg)) +
  geom_mean_lines(aes(x0 = ppg, y0 = opp_ppg), colour = "grey50", linetype = "dashed") +
  geom_sdv_logos(aes(team = team_id), league = "acb", width = 0.06) +
  scale_y_reverse() +
  labs(
    title = "Liga ACB offense and defense, 2025-26",
    subtitle = "Points per game, regular season (34 games); better defense is higher",
    x = "Points scored per game",
    y = "Points allowed per game",
    caption = caption
  ) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))
```

![Scatter plot of the 18 Liga ACB clubs' 2025-26 points scored per game
against points allowed per game, each club drawn as its logo, with
dashed lines at the league averages and the points-allowed axis
reversed.](intl-basketball-viz_files/figure-html/acb-scatter-1.png)

## 5. Twelve more leagues in one figure

The same three columns, `team_id`, `wins` and `losses`, from eleven more
hoopR readers and one from [wehoop](https://wehoop.sportsdataverse.org).
Only the column that holds the index’s id changes:

``` r

record <- function(d, league, id, wins, losses) {
  tibble(league = league, team_id = as.character(d[[id]]), wins = d[[wins]], losses = d[[losses]])
}

# Serie A's table numbers the clubs anew each season; the index has the club's own id
lba <- hoopR::lba_standings(championship_id = 596, round = 30) |>
  inner_join(select(hoopR::lba_teams(2026), team_id, club_id), by = "team_id")
# the BNXT table numbers entries per competition; `uu_team_id` is the team
bnxt <- hoopR::sportpress_standings(competition_id = 24, phase_id = 169) |>
  inner_join(select(hoopR::sportpress_competition_teams(24), competition_team_id, uu_team_id), by = "competition_team_id")

more <- bind_rows(
  record(hoopR::scb_standings(league = "bbl", season = 2026), "bbl", "team_id", "total_victories", "total_losses"),
  record(bnxt, "bnxt", "uu_team_id", "win", "loss"),
  record(hoopR::cebl_standings(2026), "cebl", "team_id", "wins", "losses"),
  record(hoopR::sportality_standings(hoopR::sportality_ssgt_uuid(2026)), "dbl", "team_id", "w", "l"),
  record(hoopR::ibba_teams(2026), "ibba", "team_uid", "wins", "losses"),
  record(lba, "lba", "club_id", "wins", "defeats"),
  record(hoopR::nbl_rosetta_standings(2026), "nbl_au", "team_id", "won", "lost"),
  record(hoopR::pleague_standings(2026), "plg", "team_id", "wins", "losses"),
  record(hoopR::tpbl_standings(division_id = 9), "tpbl", "team_id", "won", "lost"),
  record(hoopR::vtb_infobasket_standings(comp_id = 50720), "vtb", "team_id", "won", "lost"),
  record(hoopR::nbl_rosetta_standings(2026, org = "wnbl"), "wnbl", "team_id", "won", "lost")
)

# the W.League's 2025-26 Premier regular season
wjbl <- wehoop::wjbl_team_standings(season_ids = "169") |>
  transmute(team_id = as.character(team_id), wins = as.integer(wins), losses = as.integer(losses))
```

These come from a snapshot too (hoopR 3.2.0, wehoop 3.1.0, taken on
December 26, 2026).

``` r

more_names <- c(
  lba = "Lega Basket (Italy)", bbl = "Basketball Bundesliga", bnxt = "BNXT (Belgium, Netherlands)",
  vtb = "VTB United League", ibba = "Israeli Premier League", dbl = "Basketligaen (Denmark)",
  cebl = "CEBL (Canada)", nbl_au = "NBL (Australia)", wnbl = "WNBL (Australia, women)",
  tpbl = "TPBL (Taiwan)", plg = "P. League+ (Taiwan)", wjbl = "W.League (Japan, women)"
)
more <- bind_rows(more, transmute(wjbl, league = "wjbl", team_id, wins, losses)) |>
  mutate(pct = wins / (wins + losses)) |>
  arrange(league, desc(pct)) |>
  mutate(place = row_number(), .by = league) |>
  # one league at a time: an id means something only inside its own league
  mutate(known = !is.na(sdv_resolve(team_id, league[1], id_system = "team_id")), .by = league) |>
  mutate(label = factor(more_names[league], levels = more_names))

count(filter(more, !known), league, team_id)
#>   league team_id n
#> 1    dbl   67370 1
#> 2    vtb     468 1
```

Two clubs of 135 aren’t in the index, BK Amager in Denmark and Pari
Nizhny Novgorod in the VTB. They stay a grey dot below.

``` r

logo_layers <- lapply(names(more_names), \(key) {
  geom_sdv_logos(aes(team = team_id), data = filter(more, league == key, known), league = key, id_system = "team_id", width = 0.115)
})

ggplot(more, aes(place, pct)) +
  geom_hline(yintercept = 0.5, colour = "grey80", linetype = "dashed") +
  geom_point(data = filter(more, !known), colour = "grey55", size = 3) +
  logo_layers +
  facet_wrap(~label, ncol = 3, scales = "free_x") +
  scale_x_continuous(breaks = c(1, 5, 10, 15), expand = expansion(mult = 0.12)) +
  scale_y_continuous(labels = scales::label_percent(), limits = c(-0.02, 1.02), breaks = seq(0, 1, 0.25)) +
  labs(
    title = "Twelve more leagues, 2025-26",
    subtitle = "Regular-season winning percentage by place in the table",
    x = "Place",
    y = "Winning percentage",
    caption = "Data: league data services via hoopR and wehoop | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    strip.text = element_text(face = "bold"),
    plot.title = element_text(face = "bold")
  )
```

![Twelve panels, one per league, each plotting its teams' 2025-26
regular-season winning percentage against their place, with the team
logo as the point. The P. League+, VTB and Danish panels fall steeply
from top to bottom; the Taiwanese TPBL and Serie A fall more
gently.](intl-basketball-viz_files/figure-html/twelve-leagues-1.png)

## 6. Australia’s NBL with ESPN’s ids

Australia’s NBL is in the index twice, because two sources number its
clubs. The league’s own feed is `"nbl_au"` (above). ESPN’s is `"nbl"`,
and its ids are what ESPN’s standings return:

``` r

page <- jsonlite::fromJSON(
  "https://site.api.espn.com/apis/v2/sports/basketball/nbl/standings?season=2026",
  simplifyVector = FALSE
)
nbl <- bind_rows(lapply(page$standings$entries, \(entry) {
  stat <- \(name) Find(\(s) identical(s$name, name), entry$stats)$value
  tibble(
    team_id = entry$team$id, team = entry$team$displayName, wins = stat("wins"), losses = stat("losses"),
    ppg = stat("avgPointsFor"), opp_ppg = stat("avgPointsAgainst")
  )
}))
```

``` r

stopifnot(!anyNA(sdv_resolve(nbl$team_id, "nbl", id_system = "team_id")))

nbl |>
  mutate(margin = ppg - opp_ppg, team = reorder(team, margin)) |>
  ggplot(aes(margin, team)) +
  geom_vline(xintercept = 0, colour = "grey70") +
  geom_segment(aes(x = 0, xend = margin, yend = team, colour = team), linewidth = 2) +
  geom_sdv_logos(aes(team = team_id), league = "nbl", id_system = "team_id", width = 0.065) +
  scale_colour_sdv(league = "nbl") +
  scale_x_continuous(expand = expansion(mult = 0.08)) +
  labs(
    title = "Average margin in Australia's NBL, 2025-26",
    subtitle = "Points per game, 33-game regular season",
    x = "Points scored minus points allowed, per game",
    y = NULL,
    caption = "Data: ESPN | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold")
  )
```

![Horizontal chart of the ten Australian NBL clubs in 2025-26, sorted by
average margin, each a line in the club's color from zero to its margin
with the club's logo at the
end.](intl-basketball-viz_files/figure-html/nbl-margins-1.png)

## 7. The East Asia Super League’s pools

The EASL takes the best clubs of Japan, Korea, Taiwan and their
neighbors, so its field changes every season. This is the 2026-27 group
stage on December 26, 2026, from `hoopR::easl_standings(2027)`, in a gt
table grouped by pool:

``` r

easl |>
  arrange(pool, desc(wins), losses) |>
  gt(groupname_col = "pool") |>
  gt_sdv_logos(team_id, league = "easl", id_system = "team_id", height = 28) |>
  cols_label(team_id = "", team = "Team", wins = "W", losses = "L", point_difference = "Point difference") |>
  fmt_number(point_difference, decimals = 0, force_sign = TRUE) |>
  tab_header(title = "East Asia Super League, 2026-27", subtitle = "Group stage so far") |>
  tab_source_note("Data: easl.basketball via hoopR | Table: sdvplotR") |>
  gt_theme_sdv()
```

| East Asia Super League, 2026-27 |  |  |  |  |
|----|----|----|----|----|
| Group stage so far |  |  |  |  |
|  | Team | W | L | Point difference |
| Group A |  |  |  |  |
| ![Goyang Sono Skygunners](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/25/257d2b56614eec54522f533f9c000a0d8e96d8cca025515bf68f7a56431440e3.png) | Goyang Sono Skygunners | 4 | 0 | +21 |
| ![Alvark Tokyo](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/2c/2c3fcf3fd7b8361bba92c2a3b9fb731cdbbbbf9b5fd95a61e6e0f7e52cb56f62.png) | Alvark Tokyo | 2 | 2 | +39 |
| ![TSG Ghosthawks](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/a1/a1dea24bc0e8e55a6caf2e61e5eb499145b999fcd4278be26c43d0bb2d2a268f.png) | TSG Ghosthawks | 1 | 2 | −9 |
| ![South Gobi Broncos](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/9d/9d4b95c78b236fff28a1fb8f2265316fc73fcbfb2ca77d092d5d296161b7b71d.png) | South Gobi Broncos | 0 | 3 | −51 |
| Group B |  |  |  |  |
| ![Busan KCC Egis](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/a6/a6f2b883d677b5c78f85e94d58290f3072ff17100954d453f7f06b5799490a25.png) | Busan KCC Egis | 3 | 0 | +37 |
| ![Nagasaki Velca](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/72/72088346a0fe2dda414fd12559fda7a5c347c9530611b175dcf9e780a250ca38.png) | Nagasaki Velca | 3 | 1 | +16 |
| ![Taipei Fubon Braves](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/45/4581ae3cfec329fe6cc509e7203ad710031d9b9d675afe5358951fee7c1d2bd9.png) | Taipei Fubon Braves | 2 | 3 | +24 |
| ![Macau Hou Chon](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/b6/b6b93a7015c69c59f6667ff5ac2752f469524ff2cf8e2109c0450b50d377cbaf.png) | Macau Hou Chon | 0 | 4 | −77 |
| Group C |  |  |  |  |
| ![Ryukyu Golden Kings](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/22/22c1b13047dec983d34e772d2afa411eb592706d1a39f5be158c9a1ae50b6bca.png) | Ryukyu Golden Kings | 3 | 1 | +20 |
| ![Hong Kong Eastern](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/86/86ed3bf31241dde22c92d9ff8a61b81a0bee638c9b7f8c02b20e7e54fc854bb9.png) | Hong Kong Eastern | 2 | 2 | +2 |
| ![Abra Weavers](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/f0/f0f4cc033ada810b77d703da6a196685c1e38e5f67621da02198de00cf4f762a.png) | Abra Weavers | 1 | 1 | −8 |
| ![Taoyuan Pauian Pilots](https://sdv.nyc3.cdn.digitaloceanspaces.com/assets/public/sha256/ce/cef2c1e6c56b021e1dfa0cf237b677bb0afd14a520effb883b2782ce5252422e.png) | Taoyuan Pauian Pilots | 0 | 2 | −14 |
| Data: easl.basketball via hoopR \| Table: sdvplotR |  |  |  |  |

## 8. Logos without a data feed

Four more leagues have readers in hoopR whose services answer only from
some places: Spain’s FEB, Slovenia’s KZS and Germany’s women’s DBBL
refused the machine these snapshots were taken on, and the CBA had no
standings to read. The index and the logos don’t depend on them:

``` r

wall_leagues <- c(
  cba = "CBA (China)", dbbl = "DBBL (Germany, women)", feb = "FEB (Spain)", kzs = "KZS (Slovenia)"
)
wall <- lapply(names(wall_leagues), \(key) {
  teams <- arrange(sdv_teams(key), name)
  tibble(
    league = key, label = sprintf("%s\n%d teams", wall_leagues[[key]], nrow(teams)),
    team_id = teams$team_id[round(seq(1, nrow(teams), length.out = 8))]
  ) |>
    mutate(x = row_number())
}) |>
  bind_rows()

ggplot(wall, aes(x, label)) +
  lapply(names(wall_leagues), \(key) {
    geom_sdv_logos(aes(team = team_id), data = filter(wall, league == key), league = key, id_system = "team_id", width = 0.075)
  }) +
  scale_x_continuous(expand = expansion(add = 0.6)) +
  scale_y_discrete(limits = rev(unique(wall$label))) +
  labs(title = "Eight teams each from four more leagues", x = NULL, y = NULL, caption = "Viz: sdvplotR") +
  theme_minimal(base_size = 12) +
  theme(panel.grid = element_blank(), axis.text.x = element_blank(), plot.title = element_text(face = "bold"))
```

![Four rows of eight team logos each, for China's CBA, Germany's women's
DBBL, Spain's FEB and Slovenia's
KZS.](intl-basketball-viz_files/figure-html/logo-wall-1.png)

## 9. Recipe: is a good start real?

**The brief:** it’s January, and your EuroLeague club is halfway through
its season near the top of the table. But you keep winning by three and
losing by twenty. Should the owner trust the record?

**The data:** nine EuroLeague regular seasons, 2016-17 to 2025-26
without 2019-20 (which stopped in March 2020). Cut each club’s season in
half and it makes 155 club-seasons. The figures below come from the
Python version of this recipe, [international basketball in
sdvplot](https://sdvplot.sportsdataverse.org/docs/tutorials/leagues/international-basketball),
which downloads those 2,534 games and shows every step.

**The test:** a straight line from a club’s average margin to its share
of games won says how many it would normally have won. Group the clubs
by how far their record was from that, and look at what came next.

``` r

first_half <- tribble(
  ~record, ~clubs, ~`Games won,\nfirst half`, ~`What the\nmargin said`, ~`Games won,\nsecond half`,
  "a win or more too good", 35, 58.1, 48.4, 48.8,
  "about right", 85, 51.4, 51.0, 51.5,
  "a win or more too poor", 35, 38.3, 48.9, 47.7
)
stopifnot(sum(first_half$clubs) == 155)
```

``` r

steps <- names(first_half)[3:5]
steps_long <- bind_rows(lapply(steps, function(s) {
  transmute(first_half, record, clubs, step = factor(s, levels = steps), won = .data[[s]])
}))
ends <- filter(steps_long, step == steps[3]) |>
  mutate(
    label = paste0(record, " (", clubs, " clubs)"),
    y = c(49.6, 53.4, 46.2) # apart, so the labels do not touch
  )

ggplot(steps_long, aes(step, won, colour = record, group = record)) +
  geom_line(linewidth = 1.1) +
  geom_point(size = 3) +
  geom_text(aes(label = round(won)), data = filter(steps_long, step == steps[1]), nudge_x = -0.12, fontface = "bold") +
  geom_text(aes(y = y, label = label), data = ends, hjust = 0, nudge_x = 0.08) +
  scale_colour_manual(
    values = c(
      "a win or more too good" = "#d1495b", "about right" = "#8d99ae", "a win or more too poor" = "#1d3557"
    ),
    guide = "none"
  ) +
  scale_x_discrete(expand = expansion(add = c(0.3, 1.2))) +
  labs(
    title = "Is a good start real? EuroLeague clubs by how lucky their first half was",
    subtitle = "Games won (%), 155 club-seasons, 2016-17 to 2025-26 without 2019-20",
    x = NULL,
    y = "Games won (%)",
    caption = "Data: EuroLeague | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold"))
```

![Line chart of three groups of EuroLeague club-seasons. Clubs whose
record was a win or more too good for their margin won 58% of the first
half and 49% of the second; clubs about right stayed at 51%; clubs a win
or more too poor went from 38% to
48%.](intl-basketball-viz_files/figure-html/first-half-chart-1.png)

**The answer:** trust the margin. The 35 clubs that were a win or more
better than their margin won 58% of their first half and 49% of their
second, almost exactly what the margin had said. The 35 unlucky ones
went the other way, from 38% to 48%.

**Before you rely on it:** as a forecast for one club the margin is only
a little better than the record. Fitted on the older seasons and tried
on the last three, it missed by 2.16 games in 19 on average, and the
record by 2.26. Neither knows about injuries, transfers or who is left
to play.

## 10. Recipe: which league is the most balanced?

**The brief:** a streaming service wants the league where any night can
go either way. The tables above look flat in some leagues and steep in
others, but a league that plays 24 games looks steeper than one that
plays 54 even if its teams are equally good. How do you compare them?

**The data:** the final 2025-26 regular-season records of the 17 leagues
above that have finished one, the EASL left out.

**The test:** if every game were a coin flip, a team’s winning
percentage over *G* games would still spread by luck, with a standard
deviation of 0.5 / √*G*. Take that luck out of the spread you see, and
what is left is how far apart the teams really are:

``` r

balance <- bind_rows(
  transmute(top_five, league, team_id = team, wins, losses),
  transmute(more, league, team_id, wins, losses)
) |>
  mutate(games = wins + losses, pct = wins / games) |>
  summarise(
    teams = n(), games = mean(games),
    seen = sqrt(mean((pct - 0.5)^2)),
    luck = 0.5 / sqrt(games),
    leader = team_id[which.max(pct)],
    .by = league
  ) |>
  mutate(real = sqrt(pmax(seen^2 - luck^2, 0)), label = c(league_names, more_names)[league]) |>
  arrange(real)

# how sure is each estimate? play each league again 2,000 times with teams that far apart
set.seed(2026)
again <- function(teams, games, real) {
  replicate(2000, {
    strength <- pmin(pmax(rnorm(teams, 0.5, real), 0), 1)
    pct <- rbinom(teams, round(games), strength) / round(games)
    sqrt(max(mean((pct - 0.5)^2) - 0.25 / games, 0)) # the estimate above
  })
}
balance <- balance |>
  rowwise() |>
  mutate(low = quantile(again(teams, games, real), 0.1), high = quantile(again(teams, games, real), 0.9)) |>
  ungroup()
```

``` r

ggplot(balance, aes(real, reorder(label, -real))) +
  geom_segment(aes(x = low, xend = high, yend = label), colour = "#c9d6ea", linewidth = 4) +
  lapply(balance$league, \(key) {
    geom_sdv_logos(aes(team = leader), data = filter(balance, league == key), league = key, id_system = "team_id", width = 0.045)
  }) +
  scale_x_continuous(labels = scales::label_number(scale = 100), expand = expansion(mult = c(0, 0.08))) +
  labs(
    title = "How far apart are the teams, once luck is out?",
    subtitle = "Spread of winning percentage, 2025-26. Logo: the estimate, drawn as the league's best team. Bar: 80% range.",
    x = "Standard deviation of true winning percentage (points)",
    y = NULL,
    caption = "Data: league data services via hoopR and wehoop | Viz: sdvplotR"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    plot.title = element_text(face = "bold"), plot.title.position = "plot"
  )
```

![Chart of 17 leagues sorted by how far apart their teams really are, in
points of winning percentage. The logo of each league's best team marks
the estimate and a pale bar its 80% range. The EuroLeague is lowest and
the Danish Basketligaen
highest.](intl-basketball-viz_files/figure-html/balance-chart-1.png)

**The answer:** the EuroLeague. A typical team there sits about 10
points of winning percentage from .500, against 24 in the VTB United
League and 27 in Denmark. Luck matters most in the short seasons: a
24-game CEBL table spreads by 10 points even if every team is equal, so
its steep-looking table says little.

**Before you rely on it:** the bars are wide. The EuroLeague’s runs from
6 to 12 and overlaps most of the others, so the order in the middle of
the chart is loose. The gap to the VTB and Denmark is safe. This is one
season, and it ignores who played whom: the B.League’s two conferences
and the ABA League’s two groups play mostly among themselves. The P.
League+ has only four teams.

## More leagues

FIBA’s national teams (`"fiba"`) and Lithuania’s LKL (`"lkl"`) have
readers in hoopR too. For any league, [Leagues and
Identifiers](https://sdvplotR.sportsdataverse.org/articles/leagues-and-identifiers.md)
says which id joins: IBBA’s is `team_uid`, not `team_id`, Serie A’s is
`club_id` from `lba_teams()`, and the BNXT’s is `uu_team_id`.

## Related articles

- [Leagues and
  Identifiers](https://sdvplotR.sportsdataverse.org/articles/leagues-and-identifiers.md)
- [European Hockey
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/euro-hockey-viz.md)
- [NBA
  Visualizations](https://sdvplotR.sportsdataverse.org/articles/nba-viz.md)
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
