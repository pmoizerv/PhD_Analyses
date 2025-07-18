library(tidyverse) # because I'm no goth
library(ggplot2)
library(ggrepel)

setwd("/your/dir/")

# Read the table with the info
tabl <- read_table("nofilter_miss0_maf005_2l.model_FRQ.dom.fisher.adjusted")

# Read the .fai file of your assembly to get coordinates

fai <- read_table("Linum_perenne_hap1_noMit_noPlast_rm_nomoth_folded.fasta.fai", col_names = c("CHR", "SIZE","offset", "bases","bytes"))
# get a proper cumulative sum. The one already present in .fai might not be exactly what you want
fai$CUMULATIVE <- cumsum(fai$SIZE)

tabl_with_cumulative <- tabl %>% separate(SNP, into = c("SNP_name", "Position"), sep = ":") %>% mutate(Position = as.numeric(Position))  %>% arrange(CHR,Position) %>% 
    left_join(fai %>% select(CHR, CUMULATIVE, SIZE), by = "CHR") %>% mutate(Cumulative_Position = as.numeric(Position) + (CUMULATIVE - SIZE))


#Plot fun
# Calculate midpoints for the x-axis labels
chromosome_midpoints <- tabl_with_cumulative %>%
  group_by(CHR) %>%
  summarise(
    start_position = min(Cumulative_Position),
    end_position = max(Cumulative_Position),
    midpoint = (start_position + end_position) / 2
  ) %>%
  arrange(start_position)

# Unique chromosome names
chromosome_names <- unique(tabl_with_cumulative$CHR)

# Create a color mapping: alternating colors
color_mapping <- rep(c("#276FBF", "#183059"), length.out = length(chromosome_names))
names(color_mapping) <- chromosome_names

# Add the color information to your dataframe
tabl_with_cumulative$color <- color_mapping[tabl_with_cumulative$CHR]

# Set -log10(p-value) threshold for labeling points
threshold_value <- -log10(0.01)

# Set significance threshold please
sig <- 0.00001 / nrow(tabl_with_cumulative)

# Extend the x-axis limits by a certain percentage
x_range <- range(tabl_with_cumulative$Cumulative_Position)
x_extension <- diff(x_range) * 0.05  # Extend by 5% on both sides

# Plot
p <- ggplot(tabl_with_cumulative, aes(x = Cumulative_Position, y = -log10(FDR_BH), color = color)) + 
  geom_point() +
  scale_x_continuous(
    breaks = chromosome_midpoints$midpoint,
    labels = chromosome_midpoints$CHR,
    limits = c(x_range[1] - x_extension, x_range[2] + x_extension)  
  ) +
  geom_hline(
    yintercept = threshold_value, color = "grey40",
    linetype = "dashed"
  ) +
  scale_color_identity() +  # Use the colors specified in the dataframe
  labs(x = "Chromosome", y = "-log10(Adjusted p-value)") +
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 90, size = 8, vjust = 0.5),
    axis.ticks = element_blank(),
    panel.grid.major.x = element_blank(),
    panel.grid.minor.x = element_blank(),
    legend.position = "none"
  ) +
  geom_text_repel(
    data = subset(tabl_with_cumulative, -log10(FDR_BH) > threshold_value),
    aes(label = CHR),
    size = 2,  # Size of the text
    nudge_y = 0.002,  # Adjust to prevent overlap with points
    box.padding = 0.35,  # Increase space around labels
    point.padding = 0.3,  # Increase space around points
    max.overlaps = 10  # Allow as many labels as needed with Inf
  )

# Display the plot
print(p)


# For plotting single contigs:


# Read the table with the info
tabl <- read_table("nofilter_miss0_maf005_47l.model_FRQ.dom.fisher.adjusted")

# Read the .fai file of your assembly to get coordinates

fai <- read_table("Linum_perenne_hap1_noMit_noPlast_rm_nomoth_folded.fasta.fai", col_names = c("CHR", "SIZE","offset", "bases","bytes"))
# get a proper cumulative sum. The one already present in .fai might not be exactly what you want
fai$CUMULATIVE <- cumsum(fai$SIZE)

tabl_with_cumulative <- tabl %>% separate(SNP, into = c("SNP_name", "Position"), sep = ":") %>% mutate(Position = as.numeric(Position))  %>% arrange(CHR,Position) %>% 
    left_join(fai %>% select(CHR, CUMULATIVE, SIZE), by = "CHR") %>% mutate(Cumulative_Position = as.numeric(Position) + (CUMULATIVE - SIZE))

# Convert positions to megabases
library(scales)

# Plot with added labels using ggrepel
p <- ggplot(tabl_with_cumulative, aes(x = Position / 1e6, y = -log10(FDR_BH))) + 
  geom_point() +
  geom_hline(yintercept = -log10(0.05), color = "grey40", linetype = "dashed") +
  scale_x_continuous(n.breaks = 4, limits = c(0, 6), breaks = c(1, 2, 3, 4,5)) + # change if you want to zoom
  theme_minimal() +
  theme(
    axis.text.x = element_text(angle = 90, size = 8, vjust = 0.5),
    axis.ticks = element_blank(),
    panel.grid.major.x = element_blank(),
    panel.grid.minor.x = element_blank(),
    legend.position = "none"
  ) +
  labs(
    x = "Position (Mb)",
    y = "-log10(FDR BH)"
  ) +
  # geom_text_repel(
  #   data = subset(tabl_with_cumulative, -log10(FDR_BH) > -log10(0.01)),  # Only label points above the threshold
  #   aes(label = SNP_name),
  #   size = 3,  # Adjust size as needed
  #   nudge_y = 0.2,  # Adjust to avoid overlap with the horizontal line
  #   box.padding = 0.35,
  #   point.padding = 0.3,
  #   # max.overlaps = 2  # Allows as many labels as needed with Inf
  # ) 

# Display the plot
print(p)
