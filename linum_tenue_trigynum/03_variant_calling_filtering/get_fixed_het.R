#!/usr/bin/Rscript
#setwd("/Users/juanita/Documents/PhD/distyly_breakdown/03_variant_calling_filtering/")

args=commandArgs(TRUE)
options(warn=-1, warning.length=2000, scipen = 999)
wd=getwd()
cat(paste("cd", wd, "\n"), fill=T)

# Positional arguments:
# 1= alt_gt_file: file listing the GT of all samples in vcf for loci with at least one count of an alternate allele for biallelic sites. 

#args[[1]] <-"lten_ltri_pops.LG1.230.biallelic_snp.inv.filter_no_sib_01.masked_reps_lten.masked_high_cov_500bp_1.5x_50.popgeno_ltri_pop_08.alt_gt.txt"

alt_gt_file=args[[1]]

require("data.table")
require("mgsub")
require("tidyverse")

alt_gt = fread(alt_gt_file, col.names = c("locus", "sample_ID", "GT"))
#keep_loci = head(alt_gt_og$locus, n = 10000)
#alt_gt = subset(alt_gt_og, locus %in% keep_loci)

# Split file per locus
alt_gt_ls = split(alt_gt, alt_gt$locus)
No_loci = length(alt_gt_ls)

# Summarize information per locus
gt_counts = function(x) {
  # How many samples?
  No_samples = nrow(x)
  # Count GTs in locus
  tab = as.data.frame(table(x$GT))
  names(tab)[1] = c("GT")
  # Estimate percentage of each GT in the sample
  tab$percent = 100*(tab$Freq/No_samples)
  # Add locus ID
  tab$locus = rep(unique(x$locus), nrow(tab))
  tab = as.data.frame(tab)
  # Sort from largest to lowest percentage
  tab = tab[order(-tab$percent),]
  return(tab)
}

# Apply function to all listed loci
alt_gt_counts = lapply(alt_gt_ls, function(x) gt_counts(x))

# Create a df by binding those in the list
alt_gt_counts_df = do.call("rbind", alt_gt_counts)

# In which sites is het the most abundant GT?
alt_gt_counts_top = lapply(alt_gt_counts, function(x) head(x, n = 1))

# Among the most common GT across loci, what's the percent for het?
alt_gt_counts_top_df = do.call("rbind", alt_gt_counts_top)
alt_gt_counts_top_het_df = subset(alt_gt_counts_top_df, GT == "0/1")

# What's the distribution of percentage of sites determined as het?
# Note: no site was retrieved as 100% het
alt_gt_counts_top_het_summ = alt_gt_counts_top_het_df %>% 
  summarise(
  Mean = mean(percent),
  Median = median(percent),
  Min = min(percent),
  Max = max(percent),
  q25 = quantile(percent, probs = 0.25),
  q75 = quantile(percent, probs = 0.75),
  n = n())

# # What is unusually high het, when het is the most common GT?
# alt_gt_counts_top_het_q75 = alt_gt_counts_top_het_summ$q75[[1]]
# 
# # Subset based on the third quantile 
# alt_gt_counts_top_het_q75_df = subset(alt_gt_counts_df, GT == "0/1" & percent >= alt_gt_counts_top_het_q75)
# write.table(alt_gt_counts_top_het_q75_df, file = gsub(".txt", ".het_q75.txt", alt_gt_file), col.names = T, row.names = F, quote = F, sep = "\t")
# 
# # Extract loci information in bed format for further analyses
# alt_gt_counts_top_het_q75_bed = as.data.frame(do.call("rbind", strsplit(alt_gt_counts_top_het_q75_df$locus, split = ":")))
# write.table(alt_gt_counts_top_het_q75_bed, file = gsub(".txt", ".het_q75.pos", alt_gt_file), col.names = F, row.names = F, quote = F, sep = "\t")
# 
# # What is unusually high het, when het is the most common GT?
# alt_gt_counts_top_het_mean = alt_gt_counts_top_het_summ$Mean
# # Subset based on the third quantile 
# alt_gt_counts_top_het_mean_df = subset(alt_gt_counts_df, GT == "0/1" & percent >= alt_gt_counts_top_het_mean)
# write.table(alt_gt_counts_top_het_mean_df, file = gsub(".txt", ".het_mean.txt", alt_gt_file), col.names = T, row.names = F, quote = F, sep = "\t")
# 
# # Extract loci information in bed format for further analyses
# alt_gt_counts_top_het_mean_bed = as.data.frame(do.call("rbind", strsplit(alt_gt_counts_top_het_mean_df$locus, split = ":")))
# write.table(alt_gt_counts_top_het_mean_bed, file = gsub(".txt", ".het_mean.pos", alt_gt_file), col.names = F, row.names = F, quote = F, sep = "\t")
# 
# # What is unusually high het, when het is the most common GT?
# alt_gt_counts_top_het_q25 = alt_gt_counts_top_het_summ$q25[[1]]
# 
# # Subset based on the first quantile 
# alt_gt_counts_top_het_q25_df = subset(alt_gt_counts_df, GT == "0/1" & percent >= alt_gt_counts_top_het_q25)
# write.table(alt_gt_counts_top_het_q25_df, file = gsub(".txt", ".het_q25.txt", alt_gt_file), col.names = T, row.names = F, quote = F, sep = "\t")
# 
# # Extract loci information in bed format for further analyses
# alt_gt_counts_top_het_q25_pos = as.data.frame(do.call("rbind", strsplit(alt_gt_counts_top_het_q25_df$locus, split = ":")))
# write.table(alt_gt_counts_top_het_q25_pos, file = gsub(".txt", ".het_q25.pos", alt_gt_file), col.names = F, row.names = F, quote = F, sep = "\t")
# 
# # Subset to remove all top hets
# alt_gt_counts_top_het_all_df = subset(alt_gt_counts_df, GT == "0/1")
# write.table(alt_gt_counts_top_het_all_df, file = gsub(".txt", ".het_all_top.txt", alt_gt_file), col.names = T, row.names = F, quote = F, sep = "\t")
# 
# # Extract loci information in bed format for further analyses
# alt_gt_counts_top_het_all_pos = as.data.frame(do.call("rbind", strsplit(alt_gt_counts_top_het_all_df$locus, split = ":")))
# write.table(alt_gt_counts_top_het_all_pos, file = gsub(".txt", ".het_all_top.pos", alt_gt_file), col.names = F, row.names = F, quote = F, sep = "\t")

# What's the distribution of heterozygosity, even if not the most common GT for that locus wasn't the most common for a given site?
alt_gt_counts_het_df = subset(alt_gt_counts_df, GT == "0/1")

# What values describe heterozygosity across sites? 
alt_gt_counts_het_summ = alt_gt_counts_het_df %>% 
  summarise(
    Mean = mean(percent),
    Median = median(percent),
    Min = min(percent),
    Max = max(percent),
    q25 = quantile(percent, probs = 0.25),
    q75 = quantile(percent, probs = 0.75),
    n = n())

# Subset to keep sites with het larger than the median of the distribution of all hets
alt_gt_counts_het_higher_median = subset(alt_gt_counts_het_df, percent >= alt_gt_counts_het_summ$Median)
write.table(alt_gt_counts_het_higher_median, file = gsub(".txt", ".wide_het_median.txt", alt_gt_file), col.names = T, row.names = F, quote = F, sep = "\t")
write.table(as.data.frame(do.call("rbind", strsplit(alt_gt_counts_het_higher_median$locus, split = ":"))), file = gsub(".txt", ".wide_het_median.pos", alt_gt_file), col.names = F, row.names = F, quote = F, sep = "\t")

# Subset to keep sites with het larger than the mean of the distribution of all hets
alt_gt_counts_het_higher_mean = subset(alt_gt_counts_het_df, percent >= alt_gt_counts_het_summ$Mean)
write.table(alt_gt_counts_het_higher_mean, file = gsub(".txt", ".wide_het_mean.txt", alt_gt_file), col.names = T, row.names = F, quote = F, sep = "\t")
write.table(as.data.frame(do.call("rbind", strsplit(alt_gt_counts_het_higher_mean$locus, split = ":"))), file = gsub(".txt", ".wide_het_mean.pos", alt_gt_file), col.names = F, row.names = F, quote = F, sep = "\t")

# Subset to keep sites with het larger than the 4th quantile of the distribution of all hets
alt_gt_counts_het_higher_q75 = subset(alt_gt_counts_het_df, percent >= alt_gt_counts_het_summ$q75[[1]])
write.table(alt_gt_counts_het_higher_q75, file = gsub(".txt", ".wide_het_q75.txt", alt_gt_file), col.names = T, row.names = F, quote = F, sep = "\t")
write.table(as.data.frame(do.call("rbind", strsplit(alt_gt_counts_het_higher_q75$locus, split = ":"))), file = gsub(".txt", ".wide_het_q75.pos", alt_gt_file), col.names = F, row.names = F, quote = F, sep = "\t")
