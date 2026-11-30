#' code to start ggplot
#' @noRd
volcano.start.ggplot <- function(x) {
  c('# Create the plot with main aesthetics',
    glue::glue('plot <- ggplot(data_to_plot, aes(x = {x$est_string}, y = {x$p_string})) +'),
    '')
}

#' code for points at estimates
#' @noRd
volcano.p.line <- function(x) {
  if (!is.null(x$add$line)) {
    return(c('# Line at P-value threshold [line]',
             paste(x$add$line, " +"),
             ''))
  }

  make_layer(
    '# Line at P-value threshold [line]',
    f = "annotate",
    arg = c(x$addarg$line,
            'geom     = "segment"',
            'x        = {x$x_from}',
            'xend     = {x$x_to}',
            'y        = -log10({x$p_threshold})',
            'linetype = "dashed"')
  )
}

#' code for point labels
#' @noRd
volcano.point.labels <- function(x) {
  if (x$point_labels == "NULL") {
    return(NULL)
  }

  make_layer(
    '# Plot the point labels [point.labels]',
    f = "geom_text_move",
    aes = c(x$addaes$point.labels,
            'label = {column_name(x$col.label)}',
            'offset_clock = position',
            'offset_r = r',
            'line = line'),
    arg = c(x$addarg$point.labels,
            'linewidth = 0.25',
            'data = \\(x) dplyr::inner_join(x, {x$point_labels}, by = "id", suffix = c(".x", ""))')
  )
}

#' code for points at estimates
#' @noRd
volcano.points <- function(x) {
  if (!is.null(x$add$points)) {
    return(c('# Plot the points [points]',
             paste(x$add$points, " +"),
             ''))
  }

  make_layer(
    '# Plot the points [points]',
    f = "geom_point",
    aes = c(x$addaes$points,
            'colour = group',
            'shape = is.finite({x$p_string})'),
    arg = c(x$addarg$points,
            'size = 2',
            'alpha = 0.7')
  )
}


#' code for colour scale
#' @noRd
volcano.scale.colour <- function(x) {
  if (!is.null(x$add$scale.colour)) {
    return(c('# Colour scale [scale.colour]',
             paste(x$add$scale.colour, " +"),
             ''))
  }

  make_layer(
    '# Colour scale [scale.colour]',
    f = "scale_colour_manual",
    arg = c(x$addarg$scale.colour,
            'values = {x$point_colours}',
            'breaks = c("pos", "neg")')
  )
}

#' code for shape scale
#' @noRd
volcano.scale.shape <- function(x) {
  if (!is.null(x$add$scale.shape)) {
    return(c('# Shape scale [scale.shape]',
             paste(x$add$scale.shape, " +"),
             ''))
  }

  make_layer(
    '# Shape scale [scale.shape]',
    f = "scale_shape_manual",
    arg = c(x$addarg$scale.shape,
            'values = c(`TRUE` = "circle small", `FALSE` = "triangle")',
            'guide = "none"')
  )
}

#' code for x axis scale
#' @noRd
volcano.scale.x <- function(x) {
  if (!is.null(x$add$scale.x)) {
    return(c('# Set the x-axis scale [scale.x]',
             paste(x$add$scale.x, " +"),
             ''))
  }

  if (x$xscale == "identity" &&
      x$xbreaks == "NULL" &&
      is.null(x$addarg$scale.x)) {
    return(NULL)
  }

  make_layer(
    '# Set the x-axis scale [scale.x]',
    f = "scale_x_continuous",
    arg = c(x$addarg$scale.x,
            if (x$xscale != "identity") 'transform = "{x$xscale}"',
            if (x$xbreaks != "NULL") 'breaks = {x$xbreaks}',
            if (x$xlabels != "NULL") 'labels = {x$xlabels}')
  )
}

#' code for y axis scale
#' @noRd
volcano.scale.y <- function(x) {
  if (!is.null(x$add$scale.y)) {
    return(c('# Set the y-axis scale [scale.y]',
             paste(x$add$scale.y, " +"),
             ''))
  }

  if (x$ybreaks == "NULL" &&
      is.null(x$addarg$scale.y)) {
    return(NULL)
  }

  make_layer(
    '# Set the y-axis scale [scale.y]',
    f = "scale_y_continuous",
    arg = c(x$addarg$scale.y,
            if (x$ybreaks != "NULL") 'breaks = {x$ybreaks}',
            if (x$ylabels != "NULL") 'labels = {x$ylabels}')
  )

}

#' code for ckb_style()
#' @noRd

volcano.ckb.style <- function(x) {
  if (!is.null(x$add$ckb.style)) {
    return(c('# Plot like a CKB plot [ckb.style]',
             paste(x$add$ckb.style, " +"),
             ''))
  }

  make_layer(
    '# Plot like a CKB plot [ckb.style]',
    f = "ckbplotr::ckb_style",
    arg = c(x$addarg$ckb.style,
            'base_size = {x$base_size}',
            'base_line_size = {x$base_line_size}',
            'xlims = {x$xlims}',
            'ylims = {x$ylims}',
            'axis.title.margin = 0.5',
            'clip = "off"')
  )
}



#' code for titles
#' @noRd
volcano.titles <- function(x) {
  c(
    '# Add titles',
    glue::glue('xlab("{x$xlab}") +'),
    glue::glue('ylab("{x$ylab}") +'),
    if (!is.null(x$title) && !x$title %in% c("", NA)) {
      glue::glue('ggtitle("{x$title}") +')
    },
    ''
  )
}

#' code for theme
#' @noRd
volcano.theme <- function(x) {
  if (!is.null(x$add$theme)) {
    if (!is.null(x$add$end)) {
      x$add$theme <- paste(x$add$theme, " +")
    }
    return(c('# Add theme [theme]', x$add$theme, ''))
  }

  make_layer(
    '# Add theme [theme]',
    f = "theme",
    arg = c(x$addarg$theme,
            'axis.title.y = marquee::element_marquee()',
            'legend.position = "none"'),
    plus = !is.null(x$add$end)
  )
}
