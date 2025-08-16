#!/usr/bin/Rscript

# Load the relevant libraries
require("tidyverse")
require("tibble")
require("ggplot2")
require("data.table")
require("ggpubr")



args=commandArgs(TRUE)
options(warn=-1, warning.length=2000, scipen = 999)
wd=getwd()
cat(paste("cd", wd, "\n"), fill=T)

#args[[1]] <-"RD-1806-6-75-2-pin_S19_L007_R1_001.adapt.qc.trimm.fastq.gz.flag.median_500bp.mosdepth.summary.txt"
#args[[2]] <-"RD-1806-6-75-2-pin_S19_L007_R1_001.adapt.qc.trimm.fastq.gz.flag.median_500bp.regions.bed"
#args[[3]] <- 2

summ_cov=args[[1]]
windowed_cov=args[[2]]
high_cov=args[[3]]

# Read median coverage file
summ_cov_f=read.table(summ_cov, header=T)

# Subset to keep the total estimate
summ_cov_t=subset(summ_cov_f, chrom == "total")
sample_median=summ_cov_t$mean

# Read windowed estimates of median coverage
windowed_cov_f=fread(windowed_cov, col.names = c("chr", "start", "end", "median_cov"))

# Add ratio median_cov/ median_sample_cov
windowed_cov_f$ratio_median_cov=windowed_cov_f$median_cov/sample_median

# Subset to identify regions above the limit threshold
high_cov_df=subset(windowed_cov_f, ratio_median_cov >= as.numeric(high_cov))

out_name=paste(gsub(".bed", "", windowed_cov), "_high_cov_", high_cov, "x.bed", sep="")

write.table(file=out_name, high_cov_df[,c(1:3)], col.names=T, row.names=F, quote=F)
