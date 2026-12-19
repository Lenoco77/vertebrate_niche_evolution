# ---------------------------------------------------------
# functions.R
# Helper functions used by several scripts of the pipeline.
# ---------------------------------------------------------

# ----- List the families of a group (from the raw occurrence files) -----
# Returns the family names, e.g. "Mantellidae" for the file "occ_Mantellidae.txt"
list_families <- function(group) {
  files <- list.files(paste0(folder_occurrences_raw, "/", group), pattern = "^occ_.*\\.txt$")
  families <- sub("^occ_", "", sub("\\.txt$", "", files))
  return(families)
}

# ----- Is an output file up to date? -----
# TRUE if the output file exists and is more recent than all its input files.
# Used to skip families that have already been processed with the current data.
is_up_to_date <- function(output_file, input_files) {
  if (!file.exists(output_file)) {
    return(FALSE)
  }
  return(all(file.mtime(output_file) > file.mtime(input_files)))
}

# Opens a png file with the size of the chosen format (see R/parameters_figures.R).
# width: figure_width_text, figure_width_two or figure_width_full
# height: figure_height by default, or figure_height_full for the figures by class
open_png <- function(file_name, width, height = figure_height) {
  folder <- folder_figures
  if (figure_folder_name != "") {
    folder <- paste0(folder_figures, "/", figure_folder_name)
  }
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  png(paste0(folder, "/", file_name), width = width, height = height,
      units = "in", res = figure_resolution, pointsize = figure_text_size)
}

# Draws a 2 x 2 matrix with black brackets in an empty panel (2D figures of P and R).
# Diagonal values in colour_diagonal, off-diagonal values in colour_off_diagonal,
# with a short legend under the matrix.
draw_matrix_2D <- function(M, matrix_name, name_colour, label_x, label_y,
                           legend_diagonal, legend_off_diagonal,
                           colour_diagonal = "darkorange3", colour_off_diagonal = "darkmagenta") {
  plot.new()
  plot.window(xlim = c(0, 1), ylim = c(0, 1))
  
  x_col1 <- 0.48       # first column of numbers
  x_col2 <- 0.80       # second column
  y_row1 <- 0.56       # first row
  y_row2 <- 0.42       # second row
  left   <- 0.32       # left bracket
  right  <- 0.96       # right bracket
  top    <- y_row1 + 0.07
  bottom <- y_row2 - 0.07
  tick   <- 0.03
  
  # Name of the matrix, names of the columns (on top) and rows (on the left)
  text(0.64, 0.88, paste(matrix_name, "="), col = name_colour, font = 2, cex = 1.3)
  text(x_col1, 0.72, label_x, font = 3, cex = 0.9)
  text(x_col2, 0.72, label_y, font = 3, cex = 0.9)
  text(left - 0.03, y_row1, label_x, adj = c(1, 0.5), font = 3, cex = 0.9)
  text(left - 0.03, y_row2, label_y, adj = c(1, 0.5), font = 3, cex = 0.9)
  
  # Values: diagonal and off-diagonal in two colours
  text(x_col1, y_row1, formatC(M[1, 1], format = "f", digits = 2), col = colour_diagonal, font = 2, cex = 1.1)
  text(x_col2, y_row1, formatC(M[1, 2], format = "f", digits = 2), col = colour_off_diagonal, font = 2, cex = 1.1)
  text(x_col1, y_row2, formatC(M[2, 1], format = "f", digits = 2), col = colour_off_diagonal, font = 2, cex = 1.1)
  text(x_col2, y_row2, formatC(M[2, 2], format = "f", digits = 2), col = colour_diagonal, font = 2, cex = 1.1)
  
  # Black brackets
  segments(left, bottom, left, top, lwd = 2)
  segments(left, top, left + tick, top, lwd = 2)
  segments(left, bottom, left + tick, bottom, lwd = 2)
  segments(right, bottom, right, top, lwd = 2)
  segments(right, top, right - tick, top, lwd = 2)
  segments(right, bottom, right - tick, bottom, lwd = 2)
  
  # Legend under the matrix
  text(0.64, 0.24, legend_diagonal, col = colour_diagonal, font = 2, cex = 0.95)
  text(0.64, 0.14, legend_off_diagonal, col = colour_off_diagonal, font = 2, cex = 0.95)
}