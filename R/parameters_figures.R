# =========================================================
# Figures (step 6 and scripts/figures/)
# =========================================================
# Choose the format of the figures:
#  "presentation": sizes of the PowerPoint template (16:9 slide, 13.33 x 7.5 in)
#  "paper": sizes of a journal (one column = 8.5 cm, two columns = 17.5 cm)
figure_format <- "paper"

if (figure_format == "presentation") {
  # Exporting at the exact size of the template means PowerPoint does not resize
  # the image, so text sizes in R are the sizes seen on screen.
  figure_height        <- 4.25      # height of the figures (in)
  figure_height_full   <- 4.25      # height of the figures with one panel per class (in)
  figure_width_text    <- 7.4       # "Figure + text" layout (in)
  figure_width_two     <- 5.9       # "Two figures" layout, each figure (in)
  figure_width_full    <- 12.13     # "Figure only" layout (in)
  figure_resolution    <- 300       # dpi
  figure_text_size     <- 14        # pt, minimum for readability on a projector
  figure_panels        <- c(1, 4)   # one panel per class: 1 row, 4 columns
  figure_folder_name   <- ""        # figures written in results/figures/
  figure_height_page   <- 4.25      # not used in presentations (combined figure made only for the paper)
}

if (figure_format == "paper") {
  figure_height        <- 3.0       # height of the one-column figures (in)
  figure_height_full   <- 5.5       # height of the figures with one panel per class (in)
  figure_width_text    <- 3.35      # one column (8.5 cm)
  figure_width_two     <- 3.35      # one column (8.5 cm)
  figure_width_full    <- 6.89      # two columns (17.5 cm)
  figure_resolution    <- 600       # dpi, usual requirement of journals
  figure_text_size     <- 8         # pt, usual size of text in printed figures
  figure_panels        <- c(2, 2)   # one panel per class: 2 rows, 2 columns
  figure_folder_name   <- "paper"   # figures written in results/figures/paper/
  figure_height_page   <- 9.2       # full-page figure (21 cm), leaving room for the caption
}