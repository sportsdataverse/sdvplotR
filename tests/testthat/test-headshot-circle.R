skip_on_cran()

# A stand-in for a headshot (offline): 120 x 87, ESPN's 600 x 436 shape, opaque red with a clear band on the left.
fake_photo <- function(env = parent.frame()) {
  path <- withr::local_tempfile(fileext = ".png", .local_envir = env)
  px <- array(0, c(87, 120, 4))
  px[, , 1] <- 1
  px[, 31:120, 4] <- 1
  magick::image_write(magick::image_read(px), path, format = "png")
  path
}
pixels <- function(path) as.integer(magick::image_data(magick::image_read(path), "rgba")) / 255

test_that("a round headshot is a clipped circle, with the disc and ring its color asks for", {
  photo <- fake_photo()
  bare <- pixels(circle_image(photo, px = 100))
  expect_identical(dim(bare), c(100L, 100L, 4L))
  # corners clear, center the photo
  expect_identical(c(bare[1, 1, 4], bare[1, 100, 4], bare[100, 1, 4], bare[100, 100, 4]), c(0, 0, 0, 0))
  expect_equal(bare[50, 50, ], c(1, 0, 0, 1))
  # the photo's clear band stays clear without a fill
  expect_identical(bare[50, 3, 4], 0)

  ringed <- pixels(circle_image(photo, fill = "#0000FF", ring_width = 0.05, px = 100))
  expect_equal(ringed[50, 50, ], c(1, 0, 0, 1))
  # the ring at both edges, solid, over the photo on the right
  expect_equal(ringed[50, 3, ], c(0, 0, 1, 1), tolerance = 0.01)
  expect_equal(ringed[50, 98, ], c(0, 0, 1, 1), tolerance = 0.01)
  # the tinted disc behind the photo's clear band
  expect_equal(ringed[50, 10, ], c(0.65, 0.65, 1, 1), tolerance = 0.01)
  expect_identical(ringed[1, 1, 4], 0)

  no_ring <- pixels(circle_image(photo, fill = "blue", ring_width = 0, px = 100))
  expect_equal(no_ring[50, 95, ], c(1, 0, 0, 1))
})

test_that("photos narrower than the circle and unreadable ones are handled", {
  narrow <- withr::local_tempfile(fileext = ".png")
  magick::image_write(magick::image_blank(20, 100, "red"), narrow, format = "png")
  px <- pixels(circle_image(narrow, px = 100))
  expect_equal(px[50, 50, 4], 1)
  expect_identical(px[50, 10, 4], 0)
  expect_identical(circle_image("no/such/file.png"), "no/such/file.png")
})

test_that("circle_images() makes one image per photo and color and keeps NA", {
  photo <- fake_photo()
  out <- circle_images(c(photo, NA, photo, photo), c("red", "red", "blue", "red"), 0.03, 50)
  expect_identical(is.na(out), c(FALSE, TRUE, FALSE, FALSE))
  expect_identical(out[[1]], out[[4]])
  expect_false(out[[1]] == out[[3]])
  expect_identical(circle_images(c(NA_character_, NA), NA, 0.03, 50), c(NA_character_, NA))
})

test_that("geom_sdv_headshots(clip = 'circle') draws the round images", {
  photo <- fake_photo()
  drawn <- NULL
  local_mocked_bindings(
    headshot_from_id = function(player_id, league, id_system = "espn") rep(photo, length(player_id)),
    draw_image_panel = function(data, ...) {
      drawn <<- data
      ggplot2::zeroGrob()
    }
  )
  d <- data.frame(x = 1:2, y = 1:2, id = 1:2, team = c("BOS", "LAL"))
  p <- ggplot2::ggplot(d, ggplot2::aes(x, y)) +
    geom_sdv_headshots(ggplot2::aes(player_id = id, fill = team), league = "nba", clip = "circle", height = 0.2) +
    scale_fill_sdv(league = "nba")
  ggplot2::layer_grob(p)
  expect_length(unique(drawn$path), 2)
  expect_identical(dim(pixels(drawn$path[[1]])), c(480L, 480L, 4L))
  # the default is the photo as it is
  p0 <- ggplot2::ggplot(d, ggplot2::aes(x, y)) +
    geom_sdv_headshots(ggplot2::aes(player_id = id), league = "nba")
  ggplot2::layer_grob(p0)
  expect_identical(unique(drawn$path), photo)
  expect_error(geom_sdv_headshots(league = "nba", clip = "square"), "clip")
  expect_error(geom_sdv_headshots(league = "nba", clip = "circle", ring_width = 0.5), "ring_width")
})

test_that("table headshots take clip = 'circle'", {
  html <- gt::as_raw_html(gt_sdv_headshots(gt::gt(data.frame(id = "1966")), id, "nba", height = 40, clip = "circle"))
  expect_match(html, "height:40px;width:40px;border-radius:50%;object-fit:cover;", fixed = TRUE)
  expect_no_match(as.character(gt::as_raw_html(gt_sdv_headshots(gt::gt(data.frame(id = "1966")), id, "nba"))), "border-radius:50%")
  cell <- reactable_sdv_headshots("nba", height = 32, clip = "circle")("1966", 1)
  expect_match(cell, "height:32px;width:32px;border-radius:50%;", fixed = TRUE)
  expect_match(reactable_sdv_headshots("nba")("1966", 1), 'style="height:40px;vertical-align:middle;"', fixed = TRUE)
})

test_that("sdv_clear_cache() drops the round photos, so a replaced headshot is read again", {
  local_mocked_bindings(probably_cran = function() TRUE) # leaves the disk cache of the index alone
  photo <- withr::local_tempfile(fileext = ".png")
  magick::image_write(magick::image_blank(230, 230, "red"), photo, format = "png")
  round <- circle_image(photo, px = 40)
  magick::image_write(magick::image_blank(230, 230, "blue"), photo, format = "png")
  expect_identical(circle_image(photo, px = 40), round)
  expect_equal(pixels(round)[20, 20, 1:3], c(1, 0, 0), tolerance = 0.01)
  suppressMessages(sdv_clear_cache())
  expect_equal(pixels(circle_image(photo, px = 40))[20, 20, 1:3], c(0, 0, 1), tolerance = 0.01)
})
