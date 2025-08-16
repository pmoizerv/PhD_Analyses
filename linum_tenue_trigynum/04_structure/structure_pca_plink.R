#!/usr/bin/Rscript

setwd("/Users/juanita/Documents/PhD/distyly_breakdown/04_structure")

# Load libraries
library("ggplot2")
library("tidyverse")
library("Rmisc")
library("dplyr")
library("data.table")
library("ggpubr")
library("RColorBrewer")

args=commandArgs(TRUE)
options(warn=-1, warning.length=2000, scipen = 999)
wd=getwd()
cat(paste("cd", wd, "\n"), fill=T)

# Positional arguments
args[[1]] <-"lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.no_miss.biallelic_snp.recode"
args[[2]] <-"lten_ltri_pops_sample_ID_226.txt"

pca_in = args[[1]]
samples_pop = args[[2]]

# List files with PCA results for plotting matching the strings *eigenval and *eigenvec
pca_in_files = grep("eigen", list.files(pattern=pca_in), value = T)

# Read in PCA data
pca = read_table2(pca_in_files[2], col_names = FALSE)
eigenval = scan(pca_in_files[1])

# Sort out the PCA data and remove nuisance column
pca = pca[,-1]
# Set names
names(pca)[1] <- "ind"
names(pca)[2:ncol(pca)] <- paste0("PC", 1:(ncol(pca)-1))

# Add a species and population info by merging to the main data set
samples_pop_file = fread(samples_pop, header = F, col.names = c("ind", "pop"))
pca_sp_pop = merge(pca, samples_pop_file, by = "ind")

pca_sp_pop = pca_sp_pop %>%
  mutate(species = case_when(grepl("lten", pop) ~ "L. tenue",
                             grepl("ltri", pop, ignore.case = TRUE) ~ "L. trigynum"))

# Plot the eigenvalues by translating these into percentage variance explained
# First convert to percentage variance explained
pve = data.frame(PC = 1:length(eigenval), pve = eigenval/sum(eigenval)*100)
pve$cumsum = cumsum(pve$pve)

# Bar plot showing the percentage of variance each principal component explains
plot_pve = ggplot(pve, aes(PC, pve)) + 
  geom_bar(stat = "identity") +
  ylab("Percentage variance explained") + theme_light()

plot_pve_cumsum = ggplot(pve, aes(PC, cumsum)) + 
  geom_bar(stat = "identity") +
  ylab("Cumulative percentage variance explained") + theme_light()

# plot pca
plot_pca_1_2 = ggplot(pca_sp_pop, aes(PC1, PC2, col = species)) + 
  geom_point(
    aes(fill = species),
    colour = "gray48",
    pch = 21 ,
    size = 3.0,
    alpha = 0.5,
    position = position_jitter(w = 0.01, h = 0.02)) + 
  theme_light() +
  xlab(paste0("PC1 (", signif(pve$pve[1], 3), "%)")) + ylab(paste0("PC2 (", signif(pve$pve[2], 3), "%)"))+
  #coord_fixed(ratio = 0.8)+
  scale_fill_manual(
    values = c("#66c2a5", "#e78ac3"),
    name = "Species",
    labels = c("L. tenue", "L. trigynum"))+
  theme(text = element_text(size = 12)) 


plot_pca_1_3 = ggplot(pca_sp_pop, aes(PC1, PC3, col = species)) + 
  geom_point(
    aes(fill = species),
    colour = "gray48",
    pch = 21 ,
    size = 3.0,
    alpha = 0.5,
    position = position_jitter(w = 0.01, h = 0.02)) + 
  theme_light() +
  xlab(paste0("PC1 (", signif(pve$pve[1], 3), "%)")) + ylab(paste0("PC3 (", signif(pve$pve[3], 3), "%)"))+
  #coord_fixed(ratio = 0.8)+
  scale_fill_manual(
    values = c("#66c2a5", "#e78ac3"),
    name = "Species",
    labels = c("L. tenue", "L. trigynum"))+
  theme(text = element_text(size = 12)) 


ggarrange(plotlist = list(plot_pca_1_2, plot_pca_1_3), ncol=2, nrow=1,
          labels = "auto", common.legend = T)

ggsave(file = paste(pca_in, "both_sp_PCA.pdf", sep="_"), width = 18, height = 10, units = "cm")

# Now, plot PCA for each species independently

# List files with PCA results for plotting matching the strings *eigenval and *eigenvec
pca_in_files_lten = grep("eigen", list.files(pattern="vcf2pca.post_prune.lten_pops.recode.vcf2pca"), value = T)

#x= pca_in_files_lten

plot_pca_pops_per_sp = function(x, Palette = "Dark2") {
  
  # Read in PCA data
  pca = read_table2(x[2], col_names = FALSE)
  eigenval = scan(x[1])
  
  # Sort out the PCA data and remove nuisance column
  pca = pca[,-1]
  # Set names
  names(pca)[1] <- "ind"
  names(pca)[2:ncol(pca)] <- paste0("PC", 1:(ncol(pca)-1))
  
  # Add a species and population info by merging to the main data set
  samples_pop_file = fread(samples_pop, header = F, col.names = c("ind", "pop"))
  pca_sp_pop = merge(pca, samples_pop_file, by = "ind")
  
  pca_sp_pop$Pop = gsub("lten_", "L. ten. - ", pca_sp_pop$pop)
  pca_sp_pop$Pop = gsub("ltri_", "L. tri. - ", pca_sp_pop$Pop)
  pca_sp_pop$Pop = gsub("pop_", "pop. ", pca_sp_pop$Pop)
  
  # Plot the eigenvalues by translating these into percentage variance explained
  # First convert to percentage variance explained
  pve = data.frame(PC = 1:length(eigenval), pve = eigenval/sum(eigenval)*100)
  pve$cumsum = cumsum(pve$pve)
  
  # plot pca
  plot_pca_1_2 = ggplot(pca_sp_pop, aes(PC1, PC2, col = Pop)) + 
    geom_point(
      aes(fill = Pop),
      colour = "gray48",
      pch = 21 ,
      size = 3.0,
      alpha = 0.5,
      position = position_jitter(w = 0.1, h = 0.1)) + 
    theme_light() +
    xlab(paste0("PC1 (", signif(pve$pve[1], 3), "%)")) + ylab(paste0("PC2 (", signif(pve$pve[2], 3), "%)"))+
    #coord_fixed(ratio = 0.8)+
    scale_fill_manual(
      values = alpha(brewer.pal(n = length(unique(pca_sp_pop$pop)), name = Palette), 0.7),
      name = "Population")+
    theme(text = element_text(size = 12)) 
  
  
  plot_pca_1_3 = ggplot(pca_sp_pop, aes(PC1, PC3, col = Pop)) + 
    geom_point(
      aes(fill = Pop),
      colour = "gray48",
      pch = 21 ,
      size = 3.0,
      alpha = 0.5,
      position = position_jitter(w = 0.1, h = 0.1)) + 
    theme_light() +
    xlab(paste0("PC1 (", signif(pve$pve[1], 3), "%)")) + ylab(paste0("PC3 (", signif(pve$pve[3], 3), "%)"))+
    #coord_fixed(ratio = 0.8)+
    scale_fill_manual(
      values = alpha(brewer.pal(n = length(unique(pca_sp_pop$pop)), name = Palette), 0.7),
      name = "Population")+
    theme(text = element_text(size = 12)) 
  
  pca_arr = ggarrange(plotlist = list(plot_pca_1_2, plot_pca_1_3), ncol=2, nrow=1,
                      labels = "auto", common.legend = T)
  return(pca_arr)
 
}


plot_pca_pops_per_sp(x=pca_in_files_lten, Palette = "Dark2")
ggsave(file = "lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.no_miss.biallelic_snp.recode.rename.vcf2pca.post_prune.lten_pops.recode.vcf2pca.lten_pop_PCA.pdf", width = 18, height = 12, units = "cm")

# List files with PCA results for plotting matching the strings *eigenval and *eigenvec
pca_in_files_ltri = grep("eigen", list.files(pattern="vcf2pca.post_prune.ltri_pops.recode.vcf2pca"), value = T)

plot_pca_pops_per_sp(x=pca_in_files_ltri, Palette = "Set3")
ggsave(file = "lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.no_miss.biallelic_snp.recode.rename.vcf2pca.post_prune.lten_pops.recode.vcf2pca.ltri_pop_PCA.pdf", width = 18, height = 12, units = "cm")
