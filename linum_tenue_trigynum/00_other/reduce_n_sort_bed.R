#!/usr/bin/Rscript

require("tidyverse")
require("data.table")

# This simple script is used to (1) remove repeated occurences in bed files (i.e. repeated lines) and 
# (2) sort them within each chromosome. 

args=commandArgs(TRUE)
options(warn=-1, warning.length=2000, scipen = 999)
wd=getwd()
cat(paste("cd", wd, "\n"), fill=T)

#args[[1]] <-"popgeno_all_pop.regions_high_cov_1.5x_50_sig_all_pops.bed"

input_bed = args[[1]]

# Read file input_bed_dflisting all repetitive regions in all populations
input_bed_df = fread(input_bed, col.names = c("chr", "start", "end"))

# Remove the repeated ones 
mod_bed = input_bed_df %>% distinct() %>% 
  group_by(chr) %>%
  arrange(chr, as.numeric(start), as.numeric(end), .by_group = TRUE)

out_name=gsub(".bed", "", input_bed)

# Save modified bed file
write.table(mod_bed, file=paste(out_name, "mod.bed", sep="."), col.names=F, row.names=F, quote=F, sep="\t")
