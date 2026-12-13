# ---------------------------------------------------------
# figure_methods_comparison.R
# Two schemes to explain the methods of comparison
# (size "Two figures" of the PowerPoint template, side by side on one slide):
#  1. Random skewers: the same random push (beta) applied to two matrices; their
#     responses (delta z = M beta) are deflected towards the long axis of each
#     ellipse; similarity = cosine of the angle between the responses
#  2. Krzanowski: the main axes of the two ellipses; similarity = how much the
#     main axes overlap (3 of 8 axes in our data, 1 of 2 in this 2D example)
# Ellipses are fictitious; the responses are computed from them.
# Output: results/figures/method_random_skewers.png, method_krzanowski.png
# ---------------------------------------------------------

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

colour_P <- "darkcyan"
colour_R <- "firebrick"

# ----- The two fictitious ellipses: half-axes and angle (degrees) -----
long_axis <- 2.2
short_axis <- 0.7
angle_P <- 25
angle_R <- 65
beta_angle <- -10                 # direction of the random push (degrees)

# Draws an ellipse centred on 0 (half-axes a and b, angle in degrees)
draw_ellipse <- function(a, b, angle, colour) {
  t <- seq(0, 2 * pi, length.out = 200)
  r <- angle * pi / 180
  x <- a * cos(t) * cos(r) - b * sin(t) * sin(r)
  y <- a * cos(t) * sin(r) + b * sin(t) * cos(r)
  lines(x, y, col = colour, lwd = 3)
}

# Covariance matrix of an ellipse (to compute the response delta z = M beta)
ellipse_matrix <- function(a, b, angle) {
  r <- angle * pi / 180
  axes <- matrix(c(cos(r), sin(r), -sin(r), cos(r)), nrow = 2)
  return(axes %*% diag(c(a^2, b^2)) %*% t(axes))
}

# Draws an arc between two directions (degrees), with a label in the middle
draw_angle <- function(angle_1, angle_2, radius, label) {
  arc <- seq(angle_1, angle_2, length.out = 50) * pi / 180
  lines(radius * cos(arc), radius * sin(arc), lwd = 2)
  middle <- (angle_1 + angle_2) / 2 * pi / 180
  text(1.25 * radius * cos(middle), 1.25 * radius * sin(middle), label, font = 3, cex = 1.1)
}

# Opens an empty plot with the same scale on both axes
open_scheme <- function(file_name, title_text) {
  open_png(file_name, figure_width_two)
  par(mar = c(2, 0.5, 2, 0.5), xpd = NA)
  plot.new()
  plot.window(xlim = c(-3, 3.6), ylim = c(-2.4, 2.4), asp = 1)
  title(main = title_text, cex.main = 1.1)
}

# =========================================================
# 1. Random skewers
# =========================================================
beta <- c(cos(beta_angle * pi / 180), sin(beta_angle * pi / 180))
response_P <- ellipse_matrix(long_axis, short_axis, angle_P) %*% beta
response_R <- ellipse_matrix(long_axis, short_axis, angle_R) %*% beta
response_P <- 2.2 * response_P / sqrt(sum(response_P^2))     # same length for the display
response_R <- 2.2 * response_R / sqrt(sum(response_R^2))
direction_P <- atan2(response_P[2], response_P[1]) * 180 / pi
direction_R <- atan2(response_R[2], response_R[1]) * 180 / pi

open_scheme("method_random_skewers.png", "Random skewers")
draw_ellipse(long_axis, short_axis, angle_P, adjustcolor(colour_P, alpha.f = 0.5))
draw_ellipse(long_axis, short_axis, angle_R, adjustcolor(colour_R, alpha.f = 0.5))

arrows(0, 0, 1.8 * beta[1], 1.8 * beta[2], lwd = 3, length = 0.12)
arrows(0, 0, response_P[1], response_P[2], lwd = 3, length = 0.12, col = colour_P)
arrows(0, 0, response_R[1], response_R[2], lwd = 3, length = 0.12, col = colour_R)
draw_angle(direction_P, direction_R, 1.0, expression(theta))

text(1.8 * beta[1], 1.8 * beta[2], expression(beta ~ "(random push)"), pos = 1)
text(response_P[1], response_P[2], expression(Delta * z == P * beta), pos = 4, col = colour_P, font = 2)
text(response_R[1], response_R[2], expression(Delta * z == R * beta), pos = 3, col = colour_R, font = 2)

mtext(expression("similarity = cos" ~ theta ~ ", mean of 1,000 random pushes"), side = 1, line = 0.6, cex = 0.9)
invisible(dev.off())

# =========================================================
# 2. Krzanowski
# =========================================================
open_scheme("method_krzanowski.png", "") # Add Kranowski between second "" if you want to show the title
draw_ellipse(long_axis, short_axis, angle_P, colour_P)
draw_ellipse(long_axis, short_axis, angle_R, colour_R)

# Main axis of each ellipse (dashed line through the centre)
for (k in 1:2) {
  angle <- c(angle_P, angle_R)[k] * pi / 180
  colour <- c(colour_P, colour_R)[k]
  segments(-2.6 * cos(angle), -2.6 * sin(angle), 2.6 * cos(angle), 2.6 * sin(angle),
           lwd = 2.5, lty = 2, col = colour)
}
draw_angle(angle_P, angle_R, 1.3, expression(theta))

text(2.6 * cos(angle_P * pi / 180), 2.6 * sin(angle_P * pi / 180), "P", pos = 4, col = colour_P, font = 2)
text(2.6 * cos(angle_R * pi / 180), 2.6 * sin(angle_R * pi / 180), "R", pos = 3, col = colour_R, font = 2)

#mtext("similarity = overlap of the main axes (3 of 8 in our data)", side = 1, line = 0.6, cex = 0.9)
invisible(dev.off())

# =========================================================
# 3. Key idea (introduction): a climatic niche is an ellipse
# in a climate space (temperature x precipitation).
# =========================================================
corner_x <- -4.1                  # where the two axes start
corner_y <- -2.3
end_x <- 4.6                      # end of the temperature axis
end_y <- 2.3                      # end of the precipitation axis

open_png("key_idea.png", figure_width_text)
par(mar = c(0.5, 0.5, 0.5, 0.5), xpd = NA)
plot.new()
plot.window(xlim = c(-4.6, 4.8), ylim = c(-2.8, 2.5), asp = 1)

# Axes: temperature (x) and precipitation (y), with centred names
arrows(corner_x, corner_y, end_x, corner_y, lwd = 3, length = 0.15)
arrows(corner_x, corner_y, corner_x, end_y, lwd = 3, length = 0.15)
text((corner_x + end_x) / 2, corner_y - 0.4, "Temperature", font = 2)
text(corner_x - 0.4, (corner_y + end_y) / 2, "Precipitation", srt = 90, font = 2)

# Fictitious species niche: an ellipse (same as in the schemes of the methods)
t <- seq(0, 2 * pi, length.out = 200)
r <- angle_P * pi / 180
x <- 0.3 + long_axis * cos(t) * cos(r) - short_axis * sin(t) * sin(r)
y <- 0.0 + long_axis * cos(t) * sin(r) + short_axis * sin(t) * cos(r)
polygon(x, y, col = adjustcolor(colour_P, alpha.f = 0.15), border = colour_P, lwd = 3)
text(0.3, -1.45, "Climatic niche of a species", col = colour_P, font = 2)

# Long axis of the niche (dashed line through the whole ellipse)
axis_angle <- angle_P * pi / 180
axis_length <- long_axis + 0.4                  # a bit longer than the ellipse
segments(0.3 - axis_length * cos(axis_angle), 0 - axis_length * sin(axis_angle),
         0.3 + axis_length * cos(axis_angle), 0 + axis_length * sin(axis_angle),
         lty = 2, lwd = 2, col = "grey40")
text(0.3 - axis_length * cos(axis_angle), 0 - axis_length * sin(axis_angle),
     "long axis", pos = 2, col = "grey40", font = 3)

# Change in climate (black) and change in the niche (blue), from the centre of the niche
centre_x <- 0.3
centre_y <- 0
response <- ellipse_matrix(long_axis, short_axis, angle_P) %*% beta
response <- 2.3 * response / sqrt(sum(response^2))

arrows(centre_x, centre_y, centre_x + 1.8 * beta[1], centre_y + 1.8 * beta[2],
       lwd = 3, length = 0.12)
arrows(centre_x, centre_y, centre_x + response[1], centre_y + response[2],
       lwd = 3, length = 0.12, col = colour_P)
text(centre_x + 1.8 * beta[1], centre_y + 1.8 * beta[2], "change in climate", pos = 1)
text(centre_x + response[1], centre_y + response[2], "change in\nthe niche",
     pos = 4, col = colour_P, font = 2)

invisible(dev.off())
cat("Figures saved in", folder_figures, "\n")
cat("Angle between the responses (random skewers):", round(direction_R - direction_P, 1), "degrees\n")
cat("Angle between the main axes (Krzanowski):", angle_R - angle_P, "degrees\n")