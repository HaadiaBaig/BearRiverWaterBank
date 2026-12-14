#Immersive Modeling of Bear River Water Bank

#This code creates a heat map showing the themes identified in strategies
#adopted by collaborators during immsersive modeling sessions

#Last Updated : 12-11-2026
#Last Updated by: Hadia Akbar

#List of pacakges requried
packages <- c("reshape2", "ggplot2", "readr")

#Install the required packages they are not already isntalled
install <- packages[!(packages %in% installed.packages()[, "Package"])]
if (length(install)) {
  install.packages(install)}

#Load the required libraries
library(ggplot2)
library(readr)
library(reshape2)

data <- read_csv("Strategies.csv")

data$Users <- factor(data$Users,
                    levels = c("Upper UT/WY", "Lower ID", "Cache Valley", "Lower UT"))

# Reshape data for ggplot
melted <- melt(data, 
               id.vars = c("Users"),
                variable.name = "Stakeholder",
                value.name = "Frequency")

# ggplot draws the first factor level at the bottom, so sort themes from smallest to largest total
melted$Stakeholder <- reorder(melted$Stakeholder, melted$Frequency, FUN = sum)

#Choose color Waffle palette (grey = lowest, dark navy = highest)
colors <- c("#A9B3BA",   # grey       (Consume)
            "#5899D4",   # light blue (Consume, conserve)
            "#2B6CA7",   # mid blue   (Consume, lease)
            "#1F4E79")   # dark navy  (Consume, conserve, lease)


# Dark text on the lightest tiles, white text on the rest
melted$TextColor <- ifelse(melted$Frequency <= 1, "#1F4E79", "white")

max_freq <- max(melted$Frequency)

# Create figure
p <- ggplot(melted, aes(x = Users, y = Stakeholder, fill = Frequency)) +
  geom_tile() +
  scale_fill_gradientn(colors = colors,
                       values = scales::rescale(c(0, 2, 5, max_freq), from = c(0, max_freq)),
                       limits = c(0, max_freq),
                       name = "Frequency of Each Theme in Strategies")+
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 0, hjust = 1, size = 13, face = "bold"),
    axis.text.y = element_text(size = 13, face = "bold"),
    axis.title = element_text(size = 14, face = "bold"), # Format axis titles
    panel.grid = element_blank(),
    legend.position = "none",
    legend.title = element_text(size = 14),
    legend.text = element_text(size = 12),
    plot.margin = margin(20, 20, 20, 20)
  ) +
  coord_fixed(ratio = 0.5) +
  labs(
    #title = "Strategies by Stakeholder Group",
    x = "",            # Add x-axis title
    y = ""          # Add y-axis title
  ) +
  # Add text annotations for values
  geom_text(aes(label = Frequency), color = "white", size = 6, fontface = "bold")

# Print the heatmap
p

# Save the plot
ggsave("StartingStrategies.tiff", p, width = 8, height = 5, dpi = 600)

