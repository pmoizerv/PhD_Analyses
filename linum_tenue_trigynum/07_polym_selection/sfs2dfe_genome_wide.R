#!/usr/bin/Rscript

#setwd("/Users/juanita/Documents/PhD/distyly_breakdown/07_polym_selection")

args=commandArgs(TRUE)
wd=getwd()
cat(paste("cd", wd, "\n"), fill=T)
options(scipen = 100)

library("data.table")
library("tidyverse")

#args[[1]] <-"popgeno_lten_pop_06_LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50"

string_sfs=args[[1]]

#####################
#### SFS for DFE ####
#####################

# It might be more convenient to do this for each pair of data set instead of lists

# Read SFS files
sfs_list=sort(list.files(pattern=string_sfs))

# Extract SFS from a given data set
nonsyn=grep("0fold", sfs_list, value=T)
syn=grep("4fold", sfs_list, value=T)

# Read SFS as tables
nonsyn=read.table(nonsyn, header=F, stringsAsFactors=FALSE, na.strings="NA", sep=" ", skip = 1, col.names=c("bin", "counts"))
syn=read.table(syn, header=F, stringsAsFactors=FALSE, na.strings="NA", sep=" ", skip = 1, col.names=c("bin", "counts"))

# Allele count
allele_count=nrow(syn)-1

# Fold SFS
fold_sfs=function(x) {
midd=subset(x, bin == allele_count/2)
midd_counts=midd$counts
midd=midd$bin

# Remove middle record for folding
x=subset(x, bin != midd)

xtop=x %>% slice_head(n=nrow(x)/2)
xbot=x %>% slice_tail(n=nrow(x)/2)
xjoint=as.data.frame(cbind(xtop$counts, rev(xbot$counts)))
xjoint$fsfs=xjoint$V1+xjoint$V2
fsfs=c(xjoint$fsfs, midd_counts)

return(fsfs)

}

# Apply folding function to both nonsyn and syn sites
fsfs_nonsyn=fold_sfs(nonsyn)
fsfs_syn=fold_sfs(syn)

# Add zeros to each of the SFS as requested by the dfe-alpha input
fsfs_nonsyn_zero=c(fsfs_nonsyn, rep(0, as.numeric(length(fsfs_nonsyn)-1)))
fsfs_syn_zero=c(fsfs_syn, rep(0, as.numeric(length(fsfs_syn)-1)))

bind_fsfs=as.data.frame(rbind(fsfs_nonsyn_zero, fsfs_syn_zero))

dummy_divergence=as.data.frame(rbind(c(1000000, 10000), c(2000000, 20000)))
  
#########################################################
### Create files in the format required for DFE-alpha ###
#########################################################

write.table(paste0(string_sfs, ".obs.fsfs2dfe"), file=paste0(string_sfs, ".obs.fsfs2dfe.txt"), row.names=FALSE, na="", col.names=FALSE, quote=F)
# Divergence  
write.table(dummy_divergence, file=paste0(string_sfs, ".obs.fsfs2dfe.txt"), row.names=FALSE, na="", col.names=FALSE, append=TRUE, quote=F)
# No. alleles  
write.table(allele_count, file=paste0(string_sfs, ".obs.fsfs2dfe.txt"), row.names=FALSE, na="",col.names=FALSE, append=TRUE, quote=F)
# SFS
write.table(bind_fsfs, file=paste0(string_sfs, ".obs.fsfs2dfe.txt"), row.names=FALSE, na="", col.names=FALSE, append=TRUE, quote=F)
# Empty line  
write.table("\t", file=paste0(string_sfs, ".obs.fsfs2dfe.txt"), row.names=FALSE, na="",col.names=FALSE, append=TRUE, quote=F)


