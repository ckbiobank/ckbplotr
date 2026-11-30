#' Geom object for geom_text_move
#'
#' @format NULL
#' @usage NULL
#' @export
GeomTextMove <- ggproto(
  "GeomTextMove", Geom,
  required_aes = c("x", "y", "label"),

  non_missing_aes = "angle",

  default_aes = aes(
    colour = from_theme(colour %||% ink),
    family = from_theme(family),
    size = from_theme(fontsize),
    angle = 0, hjust = 0.5,
    vjust = 0.5, alpha = NA, fontface = 1, lineheight = 1.2,
    offset_x = 0,
    offset_y = 0,
    offset_clock = NULL,
    offset_r = 1,
    line = FALSE,
    linecolour = from_theme(colour %||% ink),
    linewidth = from_theme(linewidth),
    linealpha = NA,
    clip0 = 0,
    clip1 = 0.2
  ),

  setup_data = function(data, params) {
    if (!is.null(data$offset_clock) || !is.null(params$offset_clock)) {
      offset_clock <- (data$offset_clock %||% params$offset_clock) %% 12
      hjust <- approx(x = c(0, 1.5, 3, 4.5, 6, 7.5, 9, 10.5, 12),
                      y = c(0.5, 0, 0, 0, 0.5, 1, 1, 1, 0.5),
                      xout = offset_clock)[[2]]
      vjust <- approx(x = c(0, 1.5, 3, 4.5, 6, 7.5, 9, 10.5, 12),
                      y = c(0, 0, 0.5, 1, 1, 1, 0.5, 0, 0),
                      xout = offset_clock)[[2]]
      data$offset_x <- (data$offset_r %||% params$offset_r %||% 1) * sin(offset_clock / 12 * 2 * pi)
      data$offset_y <- (data$offset_r %||% params$offset_r %||% 1)  * cos(offset_clock / 12 * 2 * pi)
      data$hjust <- if (is.null(data$hjust)) hjust else ifelse(!is.na(data$hjust), data$hjust, hjust)
      data$vjust <- if (is.null(data$vjust)) vjust else ifelse(!is.na(data$vjust), data$vjust, vjust)
    }
    data
  },

  draw_panel = function(data, panel_params, coord,
                        arrow = NULL, arrow.fill = NULL,
                        parse = FALSE,
                        na.rm = FALSE, check_overlap = FALSE,
                        size.unit = "mm",
                        marquee = FALSE,
                        move_x = unit(0, "pt"),
                        move_y = unit(0, "pt")) {
    lab <- data$label
    if (parse) {
      lab <- ggplot2:::parse_safe(as.character(lab))
    }
    lab <- ggplot2:::validate_labels(lab)

    data <- coord$transform(data, panel_params)
    arrow.fill <- arrow.fill %||% data$linecolour

    data$vjust <- ggplot2:::compute_just(data$vjust, data$y, data$x, data$angle)
    data$hjust <- ggplot2:::compute_just(data$hjust, data$x, data$y, data$angle)

    size.unit <- ggplot2:::resolve_text_unit(size.unit)

    linesdata <- data[as.logical(data$line), ]

    grid::gList(
      if (!marquee) {
        grid::textGrob(
          lab,
          grid::unit(data$x, "native") + move_x + grid::unit(data$offset_x * data$size * size.unit / ggplot2:::resolve_text_unit("mm"), "mm"),
          grid::unit(data$y, "native") + move_y + grid::unit(data$offset_y * data$size * size.unit / ggplot2:::resolve_text_unit("mm"), "mm"),
          default.units = "native",
          hjust = data$hjust, vjust = data$vjust,
          rot = data$angle,
          gp = gg_par(
            col = alpha(data$colour, data$alpha),
            fontsize = data$size * size.unit,
            fontfamily = data$family,
            fontface = data$fontface,
            lineheight = data$lineheight
          ),
          check.overlap = check_overlap
        )
      } else {
        marquee::marquee_grob(
          lab,
          style = marquee::classic_style(
            base_size = data$size * size.unit,
            body_font = data$family,
            color = alpha(data$colour, data$alpha),
            lineheight = data$lineheight,
            align = "left",
            margin = marquee::trbl(0, 0, 0, 0),
            padding = marquee::trbl(0, 0, 0, 0)
          ),
          x = grid::unit(data$x, "native") + move_x + grid::unit(data$offset_x * data$size * size.unit / ggplot2:::resolve_text_unit("mm"), "mm"),
          y = grid::unit(data$y, "native") + move_y + grid::unit(data$offset_y * data$size * size.unit / ggplot2:::resolve_text_unit("mm"), "mm"),
          width = NA,
          default.units = "native",
          hjust = data$hjust, vjust = data$vjust,
          angle = data$angle
        )
      },
      if (length(linesdata$x > 0)) {
        grid::segmentsGrob(
          x0 = grid::unit(linesdata$x, "native") + move_x + grid::unit(linesdata$clip0 * linesdata$offset_x / sqrt(linesdata$offset_x^2 + linesdata$offset_y^2), "mm"),
          y0 = grid::unit(linesdata$y, "native") + move_y + grid::unit(linesdata$clip0 * linesdata$offset_y / sqrt(linesdata$offset_x^2 + linesdata$offset_y^2), "mm"),
          x1 = grid::unit(linesdata$x, "native") + move_x + grid::unit((linesdata$offset_x - linesdata$clip1 * linesdata$offset_x / sqrt(linesdata$offset_x^2 + linesdata$offset_y^2)) * linesdata$size * size.unit / ggplot2:::resolve_text_unit("mm"), "mm"),
          y1 = grid::unit(linesdata$y, "native") + move_y + grid::unit((linesdata$offset_y - linesdata$clip1 * linesdata$offset_y / sqrt(linesdata$offset_x^2 + linesdata$offset_y^2)) * linesdata$size * size.unit / ggplot2:::resolve_text_unit("mm"), "mm"),
          gp = gg_par(
            col = alpha(data$linecolour, data$linealpha),
            fill = alpha(arrow.fill, data$linealpha),
            lwd = linesdata$linewidth
          ),
          arrow = arrow
        )
      }
    )
  },

  draw_key = draw_key_text
)

#' Text that can be moved
#'
#' Text labels at an offset from data points.
#'
#' @inheritParams ggplot2::geom_text
#' @param move_x Unit value to move text horizontally (Default: unit(0, "pt"))
#' @param move_y Unit value to move text vertically (Default: unit(0, "pt"))
#' @param arrow Specification for arrow heads, as created by `grid::arrow()`.
#' @param arrow.fill Fill colour to use for the arrow head (if closed). NULL means use linecolour aesthetic.
#' @param marquee Use `marquee::marquee_grob` to create text labels. (Default: FALSE)
#'
#' @section Arguments to move text:
#'
#' The `move_x` and `move_y` arguments ...
#'
#' @section Aesthetics to offset text:
#'
#' The offset aesthetics can be use to position text labels. These offsets are
#' applied in addition to the movement by the `move_x` and `move_y` arguments.
#'
#' You can use:
#' * `offset_clock`: Clock position (0-12) of the text
#' * `offset_r`: Distance of text from data point. One unit is the text size, so
#' the distance will scale with the `size` aesthetic.
#'
#' Alternatively, use:
#' * `offset_x`: x-axis offset of the text from the data point.
#' * `offset_y`: y-axis offset of the text from the data point.
#' * `hjust`: Horizontal justification of the text relative to the offset point.
#' * `vjust`: Vertical justification of the text relative to the offset point.
#'
#' For lines connecting text to points:
#' * `line`: Logical vector to indicate if a line connected the data point to
#' the offset text should be drawn.
#' * `linecolour`: Colour of the line.
#' * `clip0`: Amount to clip the line at the data point end (units are "mm",
#' default: 0).
#' * `clip1`: Amount to clip the line at the text end (units are text size,
#' default: 0.2).
#'
#' @aesthetics GeomTextMove
#'
#' @export
geom_text_move <- make_constructor(GeomTextMove, position = "nudge")


# The geom_text_move() function and GeomTextMove ggproto were developed from the
# geom_text() function and GeomText ggproto in the ggplot2 package, found at
# https://github.com/tidyverse/ggplot2
# The ggplot2 package is released with the following license:
#
#
# # MIT License
#
# Copyright (c) 2020 ggplot2 authors
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
