# Round headshots: a photo clipped to a circle, over a tinted disc and inside a ring when a color is given. The
# framing is sdvplot-js's appendHeadshots(clip = "circle") (src/d3/faces.ts): the photo is 1.15 circles tall with
# its top just above the circle's, so the head fills the circle and the shoulders are cut by its edge.

check_clip <- function(clip, call = rlang::caller_env()) {
  rlang::arg_match0(clip, c("none", "circle"), arg_nm = "clip", error_call = call)
}

check_ring_width <- function(ring_width, call = rlang::caller_env()) {
  if (!(is.numeric(ring_width) && length(ring_width) == 1 && isTRUE(ring_width >= 0 && ring_width < 0.5))) {
    cli::cli_abort(
      "{.arg ring_width} must be a number in [0, 0.5), not {.obj_type_friendly {ring_width}}.",
      call = call
    )
  }
  ring_width
}

# The photo at `path` as a round PNG in this session's temp directory (made once per photo and look), px x px. An
# image that cannot be read comes back as its path, so ggpath handles (and reports) it as it does any other.
circle_image <- function(path, fill = NA, ring_width = 0.03, px = 480) {
  key <- rlang::hash(list(path, "circle", fill, ring_width, px))
  out <- file.path(tempdir(), "sdvplotR-images", paste0(key, ".png"))
  if (file.exists(out)) {
    return(out)
  }
  # a failed read is remembered for the session, as small_image() does
  if (isTRUE(unreadable_images[[out]])) {
    return(path)
  }
  ok <- tryCatch(
    {
      face <- as.integer(magick::image_data(
        magick::image_resize(magick::image_read(path)[1], sprintf("x%d", round(1.15 * px))), "rgba"
      )) / 255
      dir.create(dirname(out), showWarnings = FALSE, recursive = TRUE)
      magick::image_write(magick::image_read(circle_pixels(face, fill, ring_width, px)), out, format = "png")
      TRUE
    },
    error = function(e) {
      unlink(out)
      FALSE
    }
  )
  if (!ok) {
    unreadable_images[[out]] <- TRUE
    return(path)
  }
  out
}

# The pixels: `face` (height x width x RGBA in 0-1, 1.15 * px tall) centred across a px square, its top 0.025 * px
# above it, over the disc and under the ring, each edge soft over one pixel.
circle_pixels <- function(face, fill, ring_width, px) {
  shift <- round(0.025 * px)
  rows <- seq_len(px) + shift
  cols <- seq_len(px) + floor((dim(face)[2] - px) / 2)
  in_rows <- rows >= 1 & rows <= dim(face)[1]
  in_cols <- cols >= 1 & cols <= dim(face)[2]
  photo <- array(0, c(px, px, 4))
  photo[in_rows, in_cols, ] <- face[rows[in_rows], cols[in_cols], , drop = FALSE]
  mid <- (px + 1) / 2
  from_center <- sqrt(outer(seq_len(px) - mid, seq_len(px) - mid, function(y, x) x^2 + y^2))
  within <- function(radius) pmin(pmax(radius - from_center + 0.5, 0), 1)
  disc <- within(px / 2 - 0.5)
  ink <- photo[, , 4]
  if (is.na(fill)) {
    photo[, , 4] <- ink * disc
    return(photo)
  }
  color <- grDevices::col2rgb(fill, alpha = TRUE)[, 1] / 255
  ring <- if (ring_width > 0) 1 - within(px / 2 - 0.5 - ring_width * px) else matrix(0, px, px)
  out <- array(0, c(px, px, 4))
  under <- color[[4]]
  # sdvplot-js's placeholder on white, but opaque, so an overlapped face does not show through
  tint <- 1 - 0.35 * (1 - color)
  cover <- ink + under * (1 - ink)
  for (k in 1:3) {
    # straight (not premultiplied) color of the photo over the disc, then the ring over both
    mixed <- (photo[, , k] * ink + tint[[k]] * under * (1 - ink)) / pmax(cover, 1e-9)
    a <- ring * color[[4]]
    alpha <- a + cover * (1 - a)
    out[, , k] <- (color[[k]] * a + mixed * cover * (1 - a)) / pmax(alpha, 1e-9)
    out[, , 4] <- alpha * disc
  }
  out
}

# circle_image() for each row, once per distinct photo and color; NA paths stay NA
circle_images <- function(paths, fill, ring_width, px) {
  fill <- rep_len(fill, length(paths))
  key <- paste(paths, fill, sep = "\r")
  ok <- !is.na(paths)
  first <- ok & !duplicated(key)
  made <- mapply(
    circle_image, paths[first], fill[first],
    MoreArgs = list(ring_width = ring_width, px = px), USE.NAMES = FALSE
  )
  paths[ok] <- unlist(made)[match(key[ok], key[first])]
  paths
}

# A close match for an HTML <img>, in CSS alone: a round box the photo covers from the top (not scaled to 1.15 circles)
circle_css <- function(height) {
  sprintf("width:%s;border-radius:50%%;object-fit:cover;object-position:top;", height)
}
