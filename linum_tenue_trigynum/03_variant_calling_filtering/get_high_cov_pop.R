#!/usr/bin/Rscript

require("tidyverse")
require("data.table")

args=commandArgs(TRUE)
options(warn=-1, warning.length=2000, scipen = 999)
wd=getwd()
cat(paste("cd", wd, "\n"), fill=T)

# This script is used to identify windows that were repeatedly identified as showing significantly high coverage in a determined proportion of the population. 

# Positional arguments: 
# 1= win_all_pop: file contatenating windows retrieved as showing high coverage for samples of the same population. File obtained with get_high_cov_pop.sh in .bed format. 
# 2= No_ind: number of samples in the population.
# 3= threshold: 

#args[[1]] <-"popgeno_lten_pop_08.regions_high_cov_2x.bed" 
#args[[2]] <- 12
#args[[3]] <- 80

win_all_pop=args[[1]]
No_ind=args[[2]]
threshold=args[[3]]

# Read .bed file
win_all_pop_file=fread(win_all_pop, header=T)

# Exclude rows with "chr": remained after concatenation
win_all_pop_file=subset(win_all_pop_file, chr != "chr")

# Create window ID
win_all_pop_file$win_id=paste(win_all_pop_file$chr, win_all_pop_file$start, win_all_pop_file$end, sep="_")

# Count the number of occurrences of each window
win_all_pop_tb=as.data.frame(table(win_all_pop_file$win_id))

# What percentage of the samples support that windows have high coverage? 
win_all_pop_tb$per_cent=100*(win_all_pop_tb$Freq/as.numeric(No_ind))

# Keep only windows suported by `threshold` or more
win_all_pop_tb_sig=subset(win_all_pop_tb, per_cent >= as.numeric(threshold))

win_all_pop_file_sig=subset(win_all_pop_file, win_id %in% win_all_pop_tb_sig$Var1)

# Keep only regions with high coverage in LGs
win_all_pop_file_sig=subset(win_all_pop_file_sig, chr %in% grep("LG", win_all_pop_file_sig$chr, value=T))

# Keep records only once and sort them
win_all_pop_file_sig=win_all_pop_file_sig %>% distinct() %>% 
  group_by(chr) %>%
  arrange(chr, as.numeric(start), as.numeric(end), .by_group = TRUE)

out_file=paste(gsub(".bed", "", win_all_pop), threshold, "sig.bed", sep="_")
write.table(win_all_pop_file_sig[,c(1:3)], file=out_file, col.names = F, row.names = F, quote = F, sep = "\t") 
