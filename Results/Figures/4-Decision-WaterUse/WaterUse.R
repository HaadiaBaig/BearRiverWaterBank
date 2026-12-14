#Immersive Modeling of Bear River Water Bank

#This code creates a heat map showing the decisions collaborators 
#made during immsersive modeling sessions

#Last Updated : 12/09/2026
#Last Updated by: Hadia Akbar

#List of pacakges requried
packages <- c("tidyr", "ggplot2", "readr", "dplyr")

#Install the required packages they are not already isntalled
install <- packages[!(packages %in% installed.packages()[, "Package"])]
if (length(install)) {
  install.packages(install)}

# Load necessary libraries
library(ggplot2)
library(dplyr)
library(readr)
library(tidyr)

# Read data
counts <- read_csv("Decisions.csv", show_col_types = FALSE) %>%
  mutate(Decision = trimws(Decision),
         Squares  = parse_number(Percentage))  # "45%" -> 45, one square per percent

n_cols <- 10

# ---- Order of combinations (top of waffle first) ----
levels_combo <- c("Consume, conserve, lease", "Consume, lease",
                  "Consume, conserve", "Consume all")
counts <- counts %>%
  mutate(Decision = factor(Decision, levels = levels_combo)) %>%
  arrange(Decision)
stopifnot(!any(is.na(counts$Decision)))                      # every label is known

###Grid: one row per square, filled row by row from the top-left####3
waffle <- counts %>%
  uncount(Squares) %>%
  mutate(i   = row_number() - 1,
         col = i %% n_cols + 1,
         row = i %/% n_cols + 1)

legend_labels <- setNames(paste0(counts$Decision, " (", counts$Percentage, ")"), counts$Decision)
fill_colors   <- c("Consume, conserve, lease" = "#1F4E79",
                   "Consume, lease"           = "#2B6CA7",
                   "Consume, conserve"        = "#5899D4",
                   "Consume all"              = "#A9B3BA")

p <- ggplot(waffle, aes(col, row, fill = Decision)) +
  geom_tile(color = "white", linewidth = 0.8, width = 1, height = 1) +
  scale_y_reverse() +
  scale_fill_manual(values = fill_colors, labels = legend_labels, drop = FALSE) +
  coord_equal() +
  labs(fill = NULL,
       caption = paste0("Each square = 1% of water user decisions (n = ", sum(counts$Count), ")")) +
  theme_void(base_size = 14) +
  theme(legend.position = "right",
        legend.key.size = unit(1, "cm"),
        plot.caption    = element_text(hjust = 0, size = 20, color = "grey30"))

p

ggsave("Decisions.tiff", p, width = 8, height = 5, dpi = 600, bg = "white")
