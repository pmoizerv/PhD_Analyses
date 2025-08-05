library(iMKT)

### First make the iMKT files: ###

# List all CSV files in the folder. These are "fast-dfe"-like SFSs with selected/neutral columns
csv_files <- list.files(pattern = "\\.csv$")

# Loop through each CSV file
for (file in csv_files) {
    daf <- read.csv(file)
    
    ## Make the daf file
    ### Set the frequency column and rearrange
    daf$ID <- (seq.int(nrow(daf)) - 1) / (length(daf$neutral) - 1)
    daf <- daf[, c(3, 2, 1)]
    colnames(daf) <- c("daf", "Pi", "P0")
    
    ## Make the divergence file
    ### Get the total number of sites
    div_count <- as.data.frame(sum(daf$Pi))
    div_count$m0 <- sum(daf$P0)
    
    ### Get the divergent sites
    div_count$Di <- daf[nrow(daf), 2]
    div_count$D0 <- daf[nrow(daf), 3]
    ### Correct the name and rearrange
    colnames(div_count)[1] <- "mi"
    div_count <- div_count[, c(1, 3, 2, 4)]
    ### Remove first and last rows from the polymorphism file
    daf <- daf[-c(1, nrow(daf)), ]
    
    ## Save files
    population_name <- sub(".pop.csv", "", file)
    write.table(daf, file = paste0(population_name, "_iMKT_daf.txt"), sep = "\t", row.names = FALSE, quote = FALSE)
    write.table(div_count, file = paste0(population_name, "_iMKT_div.txt"), sep = "\t", row.names = FALSE, quote = FALSE)
}

### Then run iMKT from files created above: ###

# List all pairs of .txt files in the folder
txt_files <- list.files(pattern = "_iMKT_daf\\.txt$")

# Loop through each pair of files
for (file in txt_files) {
    ## Extract population name and pass files
    population_name <- sub("_iMKT_daf\\.txt", "", file)
    daf <- read.table(file, header = TRUE, sep = "\t")
    div <- read.table(paste0(population_name, "_iMKT_div.txt"), header = TRUE, sep = "\t")
    
    ## Perform asymptotic MKT
    result <- asymptoticMKT(daf, div, xlow = 0.05, xhigh = 0.95)
    
    ## Output results
    print(paste("Population:", population_name))
    print(result)
}


### *** If I get a warning because I have 0s in my daf, I go manually and do sth like that: *** ###

fail_txt_files <- list.files(pattern = "_iMKT_daf_zeros\\.txt$") # I manually renamed the txt file before

for (file in fail_txt_files) {
    ## Extract population name and pass files### First make the iMKT files: ###
    population_name <- sub("_iMKT_daf_zeros\\.txt", "", file)
    daf <- read.table(file, header = TRUE, sep = "\t")
    div <- read.table(paste0(population_name, "_iMKT_div.txt"), header = TRUE, sep = "\t")

    ## Bin the frequency column
    bin_width <- 0.1 # Maybe you'll need to change bin width
    bins <- cut(daf$daf, seq(0, 1, by = bin_width), include.lowest = TRUE)
    ### Aggregate (sum) the values in columns 2 and 3 within each bin
    sum_per_bin <- aggregate(cbind(Pi, P0) ~ bins, data = daf, sum)
    
    ## Print results
    print(sum_per_bin)
    sum_per_bin$ID <- (seq.int(nrow(sum_per_bin)) - 1) / (length(sum_per_bin$Pi) - 1)
    sum_per_bin$ID[1] <- sum_per_bin$ID[1]+0.001 # might be needed to not raise errors
    sum_per_bin$ID[nrow(sum_per_bin)] <- sum_per_bin$ID[nrow(sum_per_bin)]-0.001
    daf_mod <- sum_per_bin[c(4,2,3)]
    colnames(daf_mod)[1] <- "daf"
    result <- asymptoticMKT(daf_mod, div, xlow = 0.05, xhigh = 0.95)

    # Output results!
    print(paste("Population:", population_name))
    print(result)
}

# Post analysis stats and plotting

# Wilcoxon for statistical testing
## Separate data by group
species1_alpha <- results_df$Alpha_Asymptotic[results_df$Group == "species1"]
species2_alpha <- results_df$Alpha_Asymptotic[results_df$Group == "species2"]

# Perform Wilcoxon signed-rank test
wilcox_result <- wilcox.test(species1_alpha, species2_alpha)
print(wilcox_result)

# Plot boxplot
## read the results file
my_results <- read.csv("online_asymptotic_results.csv", nrows = 12)


# Plot # or change x, color, and fill with group if you have different species 
palpha <- ggplot(my_results, aes(x = Group, y = Alpha_Asymptotic, color = Group, fill = Group)) +
  geom_boxplot(alpha = 0.7, outliers = F) +
  geom_jitter(width = 0.1, alpha = 0.5) +  # Adjust width parameter for jitter
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray") +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid.major = element_blank(),
    panel.grid.minor = element_blank(),
    axis.line = element_line(color = "black"),
    plot.title = element_text(hjust = 0.5),
    aspect.ratio = 0.8
  )

my_results$extreme <- my_results$alpha_asymptotic. < quantile(my_results$alpha_asymptotic., probs=0.1)

ggplot(my_results, aes(x = "", y = alpha_asymptotic.)) +
  geom_jitter(width = 0.2, aes(color = extreme), alpha = 0.6) +
  geom_text(data = subset(my_results, extreme),
            aes(label = Population), 
            nudge_x = 0.3, size = 3, hjust = 0) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray") +
  scale_color_manual(values = c("FALSE" = "gray", "TRUE" = "red")) +
  labs(y = expression(alpha), x = NULL, title = "Extreme α Values Highlighted") +
  theme_minimal(base_size = 14) +
  theme(
    axis.text.x = element_blank(),
    axis.ticks.x = element_blank(),
    panel.grid.major = element_blank(),
    panel.grid.minor = element_blank(),
    plot.title = element_text(hjust = 0.5),
    aspect.ratio = 0.8
  )
