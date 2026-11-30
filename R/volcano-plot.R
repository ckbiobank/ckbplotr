#' Make a volcano plot with ggplot2
#'
#'
#' @inheritParams ckb_style
#' @param data The data frame containing estimates and p-values.
#' @param col.estimate Name of column that provides point estimates.
#' @param col.p Name of column that provides p-values.
#' @param col.label Name of column that provides labels for points.
#' @param exponentiate Exponentiate estimates before plotting and use log scale
#' on the axis. (Default: FALSE)
#' @param logscale Use log scale for the estimates axis. (Default: exponentiate)
#' @param p_threshold P-value significance threshold. (Default: 0.05)
#' @param point_colours Colours to use for points according to significance and
#' sign of estimate (Default: c(pos = "red3", neg = "blue3", null = "grey50"))
#' @param point_labels A data frame to add labels to points.
#' @param xlims A numeric vector of length two. The limits of the x-axis.
#' @param ylims A numeric vector of length two. The limits of the y-axis.
#' @param xbreaks Breaks for the x axis. Passed to ggplot2::scale_x_continuous. (Default: NULL)
#' @param ybreaks Breaks for the y axis. Passed to ggplot2::scale_y_continuous. (Default: NULL)
#' @param xlabels Labels for x axis breaks. Passed to ggplot2::scale_x_continuous. (Default: NULL)
#' @param ylabels Labels for y axis breaks. Passed to ggplot2::scale_y_continuous. (Default: NULL)
#' @param xlab Label for x-axis. (Default: "Estimate")
#' @param ylab Label for y-axis. (Default: `"**-log{.sub 10}(p-value)**"`)
#' @param title Plot title. (Default: NULL)
#' @param addaes,addarg,add
#' Methods for customising the plot. See documentation for details.
#' @param quiet Set to TRUE to not print the plot nor show generated code in the RStudio 'Viewer' pane. (Default: FALSE)
#' @param printplot Print the plot. (Default: !quiet)
#' @param showcode Show the ggplot2 code to generate the plot in RStudio 'Viewer' pane. (Default: !quiet)
#' @param envir Environment in which to evaluate the plot code. May be useful when calling this function inside another function.
#'
#' @return A list:
#' \describe{
#'   \item{plot}{the plot}
#'   \item{code}{ggplot2 code to generate the plot}
#' }
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' Creates a volcano plot with ggplot
#'
#' @details
#' The function returns the plot and ggplot2 code to create the plot.
#' In RStudio, the ggplot2 code will be shown in the viewer.
#'
#'
#' @import ggplot2
#' @export
volcano_plot <- function(data,
                         col.estimate  = c("estimate", "est", "beta", "loghr"),
                         col.p         = c("p.value", "p", "pval"),
                         col.label     = "label",
                         exponentiate  = FALSE,
                         logscale      = exponentiate,
                         p_threshold   = 0.05,
                         point_colours = c(pos = "red3",
                                           neg = "blue3",
                                           null = "grey50"),
                         point_labels  = NULL,
                         xlims         = NULL,
                         ylims         = NULL,
                         xbreaks       = NULL,
                         ybreaks       = NULL,
                         xlabels       = NULL,
                         ylabels       = NULL,
                         xlab          = "Estimate",
                         ylab          = "**-log{.sub 10}(p-value)**",
                         title         = NULL,
                         base_size     = 11,
                         base_line_size = base_size / 22,
                         addarg        = NULL,
                         addaes        = NULL,
                         add           = NULL,
                         quiet         = FALSE,
                         printplot     = !quiet,
                         showcode      = !quiet,
                         envir         = NULL) {

  # Check arguments ----
  if (length(p_threshold) > 1) {
    cli::cli_abort("{.arg p_threshold} must be a single number.")
  }

  # Match estimate and p column names ----
  column_names_in_data <- names(data)

  if (length(col.estimate[col.estimate %in% column_names_in_data]) == 0) {
    if (missing(col.estimate)) {
      cli::cli_abort("Specify the name of the column with point estimates using {.arg col.estimate} or use one of the following column names: {.var {col.estimate}}.")
    }
    cli::cli_abort("Column {.var {col.estimate}} does not exist in data frame.")
  }
  col.estimate <- col.estimate[col.estimate %in% column_names_in_data][[1]]

  if (length(col.p[col.p %in% column_names_in_data]) == 0) {
    if (missing(col.p)) {
      cli::cli_abort("Specify the name of the column with p values using {.arg col.p} or use one of the following column names: {.var {col.p}}.")
    }
    cli::cli_abort("Column {.var {col.p}} does not exist in data frame.")
  }
  col.p <- col.p[col.p %in% column_names_in_data][[1]]


  # Estimates aesthetic ----
  if (exponentiate == TRUE) {
    est_string <- paste0('exp(', column_name(col.estimate), ')')
  } else {
    est_string <- column_name(col.estimate)
  }

  # P values aesthetic ----
  p_string <- paste0('-log10(', column_name(col.p), ')')

  # Scales ----
  if (logscale == TRUE) {
    xscale <- "log"
  } else {
    xscale <- "identity"
  }

  # Limits for p threhold line ----
  x_from <- "I(0.025)"
  x_to <- "I(0.975)"
  if (!is.null(xlims)) {
    x_from <- deparse1(min(xlims))
    x_to <- deparse1(max(xlims))
  }

  # Deparsing ----
  point_labels <- deparse1(substitute(point_labels))
  xlims <- deparse1(xlims)
  ylims <- deparse1(ylims)
  xbreaks <- deparse1(xbreaks)
  ybreaks <- deparse1(ybreaks)
  xlabels <- deparse1(xlabels)
  ylabels <- deparse1(ylabels)
  point_colours <- deparse1(point_colours)

  add_new <- list()
  for (i in names(add)) {
    if (!is.null(add[[i]])) {
      add_new[[i]] <- deparse1(substitute(add)[[i]])
    }
  }
  add <- add_new

  # Create plot specification list ----
  spec <- tibble::lst(
    col.estimate,
    col.p,
    col.label,
    est_string,
    p_string,
    p_threshold,
    point_colours,
    point_labels,
    xscale,
    x_from,
    x_to,
    xlims,
    ylims,
    xbreaks,
    ybreaks,
    xlabels,
    ylabels,
    xlab,
    ylab,
    title,
    addarg,
    addaes,
    add
  )





  # Plot code ----
  plotcode <- c(
    'library(ggplot2)',
    '',
    '',
    '# Create group column for colours and id column',
    paste0('data_to_plot <- ', deparse1(substitute(data)), ' |>'),
    indent(2,
           'dplyr::mutate(group = dplyr::case_when(',
           indent(4,
                  glue::glue('{column_name(col.estimate)} > 0 & {column_name(col.p)} < {p_threshold} ~ "pos",'),
                  glue::glue('{column_name(col.estimate)} < 0 & {column_name(col.p)} < {p_threshold} ~ "neg",'),
                  glue::glue('.default = "null")) |>')
           ),
           glue::glue('dplyr::mutate(id = paste0(group, (rank({column_name(col.p)}, ties.method = "first"))), .by = group)')
    ),
    '',
    volcano.start.ggplot(spec),
    indent(2,
           shape.add.start(spec),
           volcano.p.line(spec),
           volcano.point.labels(spec),
           volcano.points(spec),
           volcano.scale.colour(spec),
           volcano.scale.shape(spec),
           volcano.scale.x(spec),
           volcano.scale.y(spec),
           volcano.titles(spec),
           volcano.ckb.style(spec),
           volcano.theme(spec),
           shape.add.end(spec)
    )
  )



  # Show code in RStudio viewer ----
  if (showcode) displaycode(plotcode)


  # If envir not provided, make new environment ----
  # with parent frame same as function call
  if (missing(envir)) envir <- new.env(parent = parent.frame())

  # Create the plot ----
  plot <- eval(parse(text = plotcode), envir = envir)
  if (printplot) print(plot)

  return(invisible(list(plot = plot,
                        code = plotcode)))
}
