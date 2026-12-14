# Immersive Modeling of Bear River Water Bank
# Bank budget, spending, delivery to GSL, and cost of delivered water by session

#Created by : Hadia Akbar
# Last Updated: 12-10-2026 by Hadia Akbar

#List of pacakges requried
packages <- c("dplyr","ggplot2", "tidyr", "readr")

#Install the required packages they are not already isntalled
install  <- packages[!(packages %in% installed.packages()[, "Package"])]

#Load required libraries
library(dplyr)
library(ggplot2)
library(tidyr)
library(readr)

#Read data (row 2 holds units, so skip
hdr  <- names(read_csv("Bank.csv", n_max = 0, show_col_types = FALSE))

bank <- read_csv("Bank.csv", skip = 2, col_names = hdr,
                 col_types = cols(.default = col_character()))
#Turn text like "$13.67 " or "1,234" into numbers (blank cells become NA)
bank <- bank %>%
  mutate(across(-Session, ~ parse_number(.x, na = c("", "NA"))))

#Order rows by budget 
bank <- bank %>%
  mutate(budget_label = ifelse(is.na(`Bank Budget`), "No budget",
                               paste0("$", `Bank Budget`, "M")),
         budget_sort  = ifelse(is.na(`Bank Budget`), 0, `Bank Budget`)) %>%
  arrange(budget_sort, `Average delivered to GSL per year`) %>%
  mutate(row = factor(row_number()))                  # keeps tied budgets on separate rows

row_labels <- setNames(bank$budget_label, bank$row)

#Long format: one panel per measure 
panel_names <- c(spent     = "Water Bank Spent\n(million $ per year)",
                 delivered = "Delivered to GSL\n(1,000 ac-ft per year)",
                 cost      = "Cost of delivered water\n($ per ac-ft)")

long <- bank %>%
  transmute(row,
            spent     = `Bank Average Spent per year`,
            delivered = `Average delivered to GSL per year`,
            cost      = `Average Cost`) %>%
  pivot_longer(-row, names_to = "measure", values_to = "value") %>%
  mutate(label   = ifelse(measure == "spent", sprintf("%.1f", value), sprintf("%.0f", value)),
         measure = factor(panel_names[measure], levels = panel_names))

# Invisible points that widen each panel so value labels fit
pad <- long %>%
  group_by(measure) %>%
  summarise(value = max(value) * 1.22, .groups = "drop") %>%
  mutate(row = bank$row[1])

#GSL Strike Team benchmarks: $30-60M per year to lease 200,000 ac-ft 
spent <- data.frame(measure = factor(panel_names["spent"], levels = panel_names),
                         xmin = 30, xmax = 60)
deliv <- data.frame(measure = factor(panel_names["delivered"], levels = panel_names),
                         x = 200)
bench <- data.frame(measure = factor(panel_names[c("spent", "delivered")], levels = panel_names),
                         x = c(45, 200), hjust = c(0.5, 1),
                         label = c("$30–60M", "Strike Team\n200k"))

#Plot 
p <- ggplot(long, aes(x = value, y = row)) +
  geom_rect(data = spent, inherit.aes = FALSE,
            aes(xmin = xmin, xmax = xmax, ymin = -Inf, ymax = Inf), fill = "grey90") +
  geom_vline(data = deliv, aes(xintercept = x),
             linetype = "dashed", colour = "grey45", linewidth = 0.4) +
  geom_col(width = 0.62, fill = "#2f6f9f") +
  geom_text(aes(label = label), hjust = -0.15, size = 5, colour = "grey20") +
  geom_text(data = bench, inherit.aes = FALSE,
            aes(x = x, y = nrow(bank) + 0.45, label = label, hjust = hjust),
            vjust = 1, size = 5, colour = "grey35", lineheight = 0.9) +
  geom_blank(data = pad) +
  facet_wrap(~ measure, nrow = 1, scales = "free_x", strip.position = "bottom") +
  scale_y_discrete(labels = row_labels) +
  scale_x_continuous(expand = expansion(mult = c(0, 0))) +
  coord_cartesian(clip = "off") +
  labs(x = NULL, y = "Bank Budget",
       caption = "Rows ordered by water bank budget (smallest at bottom).") +
  theme_minimal(base_size = 9) +
  theme(strip.placement = "outside",                 # x titles below tick labels
        strip.text      = element_text(size = 19, face = "bold", lineheight = 0.95,
                                       margin = margin(t = 8)),
        panel.grid      = element_blank(),
        axis.line       = element_line(colour = "grey55", linewidth = 0.4),
        axis.ticks.x    = element_line(colour = "grey55", linewidth = 0.4),
        axis.text.x     = element_text(size = 18, colour = "grey35"),
        axis.text.y     = element_text(size = 18, colour = "black"),
        axis.title.y    = element_text(size = 20, face = "bold", margin = margin(r = )),
        panel.spacing.x = unit(2, "lines"),
        plot.caption    = element_text(hjust = 0, size = 16, colour = "grey40"),
        plot.caption.position = "plot",
        plot.margin     = margin(10, 20, 10, 10))
p

ggsave("Bank_Summary.tiff", p, width = 14, height = 8, dpi = 1200, bg = "white")

