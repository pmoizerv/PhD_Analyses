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

#args[[1]] <-"popgeno_usfs_fsfs"

out_name=args[[1]]

# This script is used to process and plot the estimated usfs using the output of vcf_GT2usfs.sh.

# List all files in dir matching the string "tab.txt": uusfs with invariants
sfs = list.files(pattern="SFS_fold.t.txt")

# Read files, keep file name linked to its corresponding table
sfs_ls = lapply(sfs, function(x) read.table(x, col.names = "Freq"))

# Name df in lists after file name
sfs_ls = setNames(sfs_ls, sfs)

# Add row number in a different column
sfs_ls=lapply(sfs_ls, function(x) rownames_to_column(x, "nsite")) 
sfs_df=rbindlist(sfs_ls, idcol="name")

# Split into lists per sample again
sfs_ls=split(sfs_df, sfs_df$name)

plot_sfs = function(x) {
ggplot(data=x, aes(x=as.numeric(nsite), y=as.numeric(Freq))) +
  geom_bar(stat="identity")+
  theme_classic()+
  scale_y_continuous(expand = c(0, 0))+
  scale_x_continuous(breaks = seq(0, nrow(x)))+
  ggtitle(paste(unique(x$name))) +
  xlab("n-site") + ylab("Freq")
}

plot_sfs_ls=lapply(sfs_ls, function(x) plot_sfs(x))

pdf(paste(out_name, ".sfs.pdf", sep=""), width=10, height=30)
ggarrange(plotlist=plot_sfs_ls, ncol=1, nrow=length(plot_sfs_ls),
          common.legend=F)
dev.off()

# Unfolded
# List all files in dir matching the string "tab.txt": usfs with invariants
usfs = list.files(pattern="tab.txt")

# Read files, keep file name linked to its corresponding table
usfs_ls = lapply(usfs, function(x) read.table(x, header =T))

# Name df in lists after file name
usfs_ls = setNames(usfs_ls, usfs)

# Add row number in a different column
usfs_df=rbindlist(usfs_ls, idcol="name")

# Split into lists per sample again
usfs_ls=split(usfs_df, usfs_df$name)
usfs_ls=lapply(usfs_ls, function(x) rename(x, name = name, nsite = bin, Freq = count))

usfs_ls=lapply(usfs_ls, function(x) subset(x, nsite != 0))

plot_usfs_ls=lapply(usfs_ls, function(x) plot_sfs(x))

pdf(paste(out_name, ".usfs.pdf", sep=""), width=15, height=30)
ggarrange(plotlist=plot_usfs_ls, ncol=1, nrow=length(plot_usfs_ls),
          common.legend=F)
dev.off()
