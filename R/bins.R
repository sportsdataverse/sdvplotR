# Square and hexagonal binning, ported from sdvplot-js `@sportsdataverse/sdvplot/bins`
# (packages/sdvplot/src/bins/{hexbin,squarebin}.ts). The hexagon lattice is d3-hexbin 0.2.2's
# (src/hexbin.js:23-72, Copyright 2012-2016 Mike Bostock, BSD-3-Clause), so bins, their order and their
# centres equal d3-hexbin's, sdvplot-js's and sdvplot's. tests/testthat/test-bins.R checks them against
# sdvplot-js run in node on 2000 real shots (data-raw/sdvplot_bins_oracle.mts).

# A hexagon of circumradius r has area (3 * sqrt(3) / 2) * r^2: the square of equal area has side r * this
# (sdvplot-js squarebin.ts EQUAL_AREA).
equal_area_factor <- sqrt(1.5 * sqrt(3))

# The lattice from the user's options: list(shape, size), size = the hexagon's circumradius or the square's side.
# `unset`: the caller left `shape` to its default, which was "hex" up to 0.3.0, so a bare `radius` says what changed.
bin_lattice <- function(shape, radius, side, equal_area, unset = FALSE, call = rlang::caller_env()) {
  shape <- rlang::arg_match0(shape, c("hex", "square"), error_call = call)
  check_equal_area(equal_area, shape, call)
  # one size argument: hexagons a radius, squares a side or the radius of the hexagon whose area they have
  by_radius <- shape == "hex" || equal_area || (is.null(side) && !is.null(radius))
  v <- if (by_radius) radius else side
  if (is.null(v) || !is.null(if (by_radius) side else radius)) {
    takes <- if (shape == "hex" || equal_area) {
      "{.arg radius}, not {.arg side}"
    } else {
      "{.arg side} or {.arg radius}, one of the two"
    }
    cli::cli_abort(
      paste0("{.code shape = \"{shape}\"}{if (equal_area) ' with equal_area = TRUE'} takes ", takes, "."),
      call = call
    )
  }
  if (unset && by_radius && !equal_area) {
    rlang::inform(
      c(
        "sdvplotR now bins into squares by default.",
        i = "`radius` alone draws squares with the area of that hexagon; pass `shape = \"hex\"` for the hexagons."
      ),
      class = "sdvplotR_square_default", .frequency = "once", .frequency_id = "sdvplotR_square_default"
    )
  }
  list(shape = shape, size = bin_size(v, if (by_radius) "radius" else "side", shape == "square" && by_radius, call))
}

check_equal_area <- function(equal_area, shape, call) {
  if (!isTRUE(equal_area) && !isFALSE(equal_area)) {
    cli::cli_abort("{.arg equal_area} must be {.code TRUE} or {.code FALSE}.", call = call)
  }
  if (shape == "hex" && equal_area) {
    cli::cli_abort("{.arg equal_area} is for squares; hexagons are sized by {.arg radius}.", call = call)
  }
}

# The size checked, and a square's side worked out from a hexagon's radius
bin_size <- function(v, arg, equal_area, call) {
  if (!(is.numeric(v) && length(v) == 1 && is.finite(v) && v > 0)) {
    cli::cli_abort("{.arg {arg}} must be a finite number > 0, not {.obj_type_friendly {v}}.", call = call)
  }
  size <- if (equal_area) v * equal_area_factor else v
  if (!is.finite(size * 2)) { # the hexagon lattice's row spacing is 2 * size: past the double range it is Inf
    cli::cli_abort("{.arg {arg}} = {v} is too large: the cell spacing overflows.", call = call)
  }
  size
}

# JavaScript's Math.round: halves go toward +Inf (R's round() goes to even).
js_round <- function(v) {
  f <- floor(v)
  f + (v - f >= 0.5)
}

# Each finite point's cell centre: list(x, y, keep), x and y for the kept points only.
bin_centres <- function(x, y, lattice) {
  keep <- is.finite(x) & is.finite(y)
  x <- x[keep]
  y <- y[keep]
  r <- lattice$size
  if (lattice$shape == "square") {
    cx <- js_round(x / r) * r
    cy <- js_round(y / r) * r
    if (!all(is.finite(cx) & is.finite(cy))) { # a side so small that x / side overflows
      cli::cli_abort("{.arg side} = {r} is too small for these coordinates: a cell centre overflows.")
    }
  } else {
    # d3-hexbin hexbin.js:28-47, operation for operation (the same doubles as sdvplot-js)
    dx <- r * 2 * sin(pi / 3)
    dy <- r * 1.5
    py <- y / dy
    pj <- js_round(py)
    odd <- pj %% 2 != 0
    px <- x / dx - odd / 2
    pi_ <- js_round(px)
    py1 <- py - pj
    px1 <- px - pi_
    pi2 <- pi_ + ifelse(px < pi_, -1, 1) / 2
    pj2 <- pj + ifelse(py < pj, -1, 1)
    px2 <- px - pi2
    py2 <- py - pj2
    # the second candidate only past a third of a row, and only when strictly nearer in lattice units: the
    # documented d3-hexbin quirk that leaves 1-2% of points just outside their drawn hexagon. Do not "fix" it.
    swap <- abs(py1) * 3 > 1 & px1 * px1 + py1 * py1 > px2 * px2 + py2 * py2
    pi_[swap] <- pi2[swap] + ifelse(odd[swap], 1, -1) / 2
    pj[swap] <- pj2[swap]
    cx <- (pi_ + (pj %% 2 != 0) / 2) * dx
    cy <- pj * dy
  }
  # -0 folds to 0 (sdvplot-js `|| 0`), so the cell at the origin has one id
  list(x = cx + 0, y = cy + 0, keep = keep)
}

# JavaScript's Number#toString for ordinary magnitudes: the shortest decimal that reads back as the same double.
# ponytail: no exponent form, so ids differ from JS below 1e-6 or from 1e21 in magnitude (never court data).
js_number <- function(v) {
  out <- trimws(formatC(v, digits = 15, format = "fg"))
  for (d in 16:17) {
    bad <- read_numbers(out) != v
    if (!any(bad)) break
    out[bad] <- trimws(formatC(v[bad], digits = d, format = "fg"))
  }
  out
}

# Read decimal strings back with C's strtod (through jsonlite's parser): it rounds correctly everywhere, while
# as.numeric() is R's own parser, one ulp off on macOS arm64 (no 80-bit long double), which turned
# "96.71129386411877" into a 17-digit id there.
read_numbers <- function(s) jsonlite::parse_json(paste0("[", paste(s, collapse = ","), "]"), simplifyVector = TRUE)

cell_ids <- function(cx, cy) paste0(js_number(cx), rep_len(",", length(cx)), js_number(cy))

#' Bin points into squares or hexagons
#'
#' @description `sdv_bins()` bins x/y points into axis-aligned squares
#'   (`shape = "square"`, the default) or pointy-top hexagons (`shape =
#'   "hex"`) and returns one row per cell: its id, center, count and the
#'   rows it holds. `sdv_bin_ids()` returns each point's cell id instead, the
#'   key that links a point to its cell in an interactive chart
#'   ([geom_sdv_bins_interactive()]). The lattice is the one sdvplot (Python)
#'   and sdvplot-js (`binner()`) use, with the same argument names, so all three
#'   put the same points in the same cells with the same ids.
#' @details Sizes are in the points' own units (data space, not pixels): a
#'   hexagon has circumradius `radius`, and a square side `side`. A square
#'   sized by `radius` instead has the area of a hexagon of that circumradius
#'   (side `radius * sqrt(3 * sqrt(3) / 2)`, about `1.6119 * radius`), so a
#'   hex chart and a square chart of the same data have cells of one area.
#'   Both lattices have a cell centered on `origin`, `c(0, 0)` by default:
#'   for a hoop-centered lattice, origin = the basket's coordinates (the points
#'   are binned as `x - origin[1]`, `y - origin[2]` and the centers shifted
#'   back, so ids are still the absolute centers).
#'
#'   * Hexagons are d3-hexbin's lattice: rows `1.5 * radius` apart, columns
#'     `sqrt(3) * radius` apart, odd rows shifted half a column. Each point
#'     goes to the center d3-hexbin picks, which is close to but not exactly
#'     the nearest one, so about 1-2% of points sit just outside the hexagon
#'     drawn for their cell (22 of 2000 real shots at radius 10). That is
#'     faithful to d3-hexbin, sdvplot-js and sdvplot.
#'   * Squares are centered on `(i * side, j * side)` and half-open: a point
#'     exactly on an edge goes to the higher cell (JavaScript's `Math.round()`,
#'     which d3-hexbin uses). Every point lies inside its square.
#'
#'   Cells come in first-seen order: the cell of the first point first.
#'   Points with a missing or non-finite coordinate are skipped (sdvplot-js
#'   skips `NaN`; it would put an infinite one in a cell of its own).
#'
#'   **Ids are strings**, as in sdvplot-js's linked interactivity: a cell's id
#'   is `"x,y"`, its center written as JavaScript writes a number (the
#'   shortest decimal that reads back exactly, `-0` as `0`), the
#'   `data-sdv-id` sdvplot-js stamps on the cell. The rim cell of a shot chart
#'   in the NBA legacy frame is `"0,0"` for either shape.
#' @param x,y Numeric vectors of point coordinates, the same length.
#' @param shape `"square"` (the default) or `"hex"`. Up to sdvplotR 0.3.0 the
#'   default was `"hex"`.
#' @param side The squares' side.
#' @param radius The hexagons' circumradius; for squares, in place of `side`,
#'   the circumradius of the hexagon whose area each square has.
#' @param equal_area For squares: `TRUE` insists on sizing them by `radius`.
#'   Giving `radius` is enough, so this is rarely needed.
#' @param origin The point a cell is centered on, `c(x, y)` in the points'
#'   units: a hoop-centered lattice, origin = the basket's coordinates. The
#'   default `c(0, 0)` centers a cell on the data origin.
#' @param weights `NULL` (the default) or a numeric vector as long as `x`,
#'   each point's weight (points scored, say). A cell's `weight` is the sum of
#'   its points' weights; a missing or non-finite weight counts 0, but the
#'   point is still binned and counted.
#' @return `sdv_bins()`: a data frame with one row per cell, in first-seen order:
#'   | col_name | type | description |
#'   |---|---|---|
#'   | cell_id | character | The cell's id, `"x,y"` (see Details) |
#'   | x | numeric | The cell center's x, in the points' units |
#'   | y | numeric | The cell center's y, in the points' units |
#'   | count | integer | Points in the cell |
#'   | weight | numeric | The sum of the cell's points' `weights` (its `count` without `weights`) |
#'   | rows | list | Integer positions (1-based) of the cell's points in `x` / `y`, in input order |
#'
#'   `sdv_bin_ids()`: a character vector as long as `x`, each point's cell id
#'   (`NA` for a skipped point).
#' @seealso [geom_sdv_bins()] to draw the cells, [geom_sdv_bins_interactive()]
#'   to link them to their points.
#' @export
#' @examples
#' # three Brooklyn shots of 2025-26, NBA legacy frame (tenths of a foot,
#' # hoop at the origin): the two at the rim share a 1.5 ft square
#' x <- c(0, -1, -44)
#' y <- c(0, 7, 252)
#' sdv_bins(x, y, side = 15)
#' sdv_bins(x, y, shape = "hex", radius = 10)
#' # squares with that hexagon's area
#' sdv_bins(x, y, shape = "square", radius = 10)
#' sdv_bin_ids(x, y, side = 15)
#' # the same shots in feet from the baseline, the hoop at (0, 5.25): a
#' # hoop-centered lattice puts them in the same cells, weighted by points
#' sdv_bins(x / 10, y / 10 + 5.25, side = 1.5, origin = c(0, 5.25), weights = c(2, 2, 3))
sdv_bins <- function(x, y, shape = "square", radius = NULL, side = NULL, equal_area = FALSE, origin = c(0, 0),
                     weights = NULL) {
  b <- bin_points(x, y, bin_lattice(shape, radius, side, equal_area, missing(shape)), origin)
  if (!is.null(weights) && !(is.numeric(weights) && length(weights) == length(b$keep))) {
    cli::cli_abort("{.arg weights} must be {.code NULL} or a numeric vector as long as {.arg x}.")
  }
  members <- unname(split(which(b$keep), b$cell))
  cells <- bin_cells(b, weights)
  cells$rows <- I(members)
  cells
}

#' @rdname sdv_bins
#' @export
sdv_bin_ids <- function(x, y, shape = "square", radius = NULL, side = NULL, equal_area = FALSE, origin = c(0, 0)) {
  b <- bin_points(x, y, bin_lattice(shape, radius, side, equal_area, missing(shape)), origin)
  out <- rep(NA_character_, length(b$keep))
  out[b$keep] <- b$id
  out
}

# Each kept point's centre, id and cell number (first-seen order), plus the keep mask. The lattice is shifted to
# `origin`: bin x - ox, y - oy, then add the origin back to the centres (c(0, 0) leaves every double as it was).
bin_points <- function(x, y, lattice, origin = c(0, 0), call = rlang::caller_env()) {
  if (!is.numeric(x) || !is.numeric(y) || length(x) != length(y)) {
    cli::cli_abort("{.arg x} and {.arg y} must be numeric vectors of the same length.", call = call)
  }
  if (!(is.numeric(origin) && length(origin) == 2 && all(is.finite(origin)))) {
    cli::cli_abort("{.arg origin} must be two finite numbers, {.code c(x, y)}.", call = call)
  }
  ox <- as.double(origin[[1]])
  oy <- as.double(origin[[2]])
  dx <- as.double(x) - ox
  dy <- as.double(y) - oy
  # a finite point shifted past the double range would be dropped as missing: refuse instead
  if (any(is.finite(x) & !is.finite(dx)) || any(is.finite(y) & !is.finite(dy))) {
    cli::cli_abort("{.arg origin} is too far from {.arg x} or {.arg y}: the shifted coordinates overflow.", call = call)
  }
  b <- bin_centres(dx, dy, lattice)
  b$x <- b$x + ox
  b$y <- b$y + oy
  b$id <- cell_ids(b$x, b$y)
  b$cell <- match(b$id, unique(b$id))
  b
}

# One row per cell: id, centre, count and weight (the sum of the kept points' weights, non-finite ones 0; the
# count when `weights` is NULL).
bin_cells <- function(b, weights = NULL) {
  first <- !duplicated(b$cell)
  n <- sum(first)
  count <- tabulate(b$cell, nbins = n)
  weight <- as.double(count)
  if (!is.null(weights)) {
    w <- as.double(weights[b$keep])
    w[!is.finite(w)] <- 0
    weight <- vapply(split(w, factor(b$cell, levels = seq_len(n))), sum, numeric(1), USE.NAMES = FALSE)
  }
  data.frame(cell_id = b$id[first], x = b$x[first], y = b$y[first], count = count, weight = weight)
}

# A cell's vertices around (0, 0): a pointy-top hexagon of circumradius `size` (d3-hexbin's vertex order,
# sdvplot-js hexagonPoints) or a square of side `size` (squarePoints).
cell_vertices <- function(shape, size) {
  if (shape == "square") {
    h <- size / 2
    return(list(x = c(-h, h, h, -h), y = c(-h, -h, h, h)))
  }
  a <- seq(0, 5) * pi / 3
  list(x = sin(a) * size, y = -cos(a) * size)
}
