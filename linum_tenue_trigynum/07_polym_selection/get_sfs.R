#!/usr/bin/Rscript

# NOTE: Before running this script makre sure to:
# 1- Load the module R_packages
# 2- Locate the script vcf2sfs.R in the working directory. vcf2sfs.R (v2) can be downloaded from https://github.com/shenglin-liu/vcf2sfs (Liu et al. 2018, Molecular Ecology, 27: 4725-4743). 

# Usage:
# Rscript get_sfs.R biallelic_snp.inv.vcf pop_map_file

# Arguments:
# 1- biallelic_snp.inv.vcf= vcf file containing only biallelic SNPs and invariant sites for all populations to be analyzed. 
# 2- pop_map_file= a two-columns file listing samples in vcf in the order they appear in the vcf file in the first column, and the population they belong to in the second column. 

library("ggplot2")
library("gridExtra")
library("cowplot")
library("ggpubr")
library("grid")
library("magick")
library("pdftools")

# Source vcf2sfs.R
source("vcf2sfs.R")

args=commandArgs(TRUE)
options(warn=-1, warning.length=2000, scipen = 999)
wd=getwd()
cat(paste("cd", wd, "\n"), fill=T)

# args[[1]] <-"ltenue_pop_6_8.LG1.51.biallelic_snp.inv.vcf"
# args[[2]] <-"sample_ID_pop.txt"

vcf=args[[1]]
sample_pop=args[[2]]

vcf_name=gsub(".vcf", "", vcf)

# Extract GT information from vcf 
mygt=vcf2gt(vcf, sample_pop)

# Identify pop names provided in pop_map file to conduct analyses for each of them
sample_pop_df=read.table(sample_pop)
sample_pop_ls=split(sample_pop_df, sample_pop_df$V2)

# Obtain SFS for population specified in the argument pop_ID
# SFS=gt2sfs.raw(mygt, pop)

SFS_ls=lapply(sample_pop_ls, function(x) gt2sfs.raw(mygt, unique(x$V2)))

# Fold previously obtained SFS
# fSFS=fold.sfs(SFS)

fSFS_ls=lapply(SFS_ls, function(x) fold.sfs(x))

# Turn SFS into data frame 
# SFS=as.data.frame(SFS)
SFS_ls_df=lapply(SFS_ls, function(x) as.data.frame(x))

# Save to table
lapply(SFS_ls_df, function(x) write.table(x, file=paste(vcf_name, ".", names(x)[1], ".SFS.txt", sep=""), quote=F, row.names=F, col.names=T))

# Turn SFS into data frame 
# fSFS=as.data.frame(fSFS)
fSFS_ls_df=lapply(fSFS_ls, function(x) as.data.frame(x))

# Save to table
lapply(fSFS_ls_df, function(x) write.table(x, file=paste(vcf_name, ".", names(x)[1], ".fSFS.txt", sep=""), quote=F, row.names=F, col.names=T))

# Plot SFS
SFS_ls_df=lapply(names(SFS_ls_df), function(x) transform(SFS_ls_df[[x]], pop = x))
SFS_ls_df=lapply(SFS_ls_df, setNames, c("nsite", "Freq", "Pop"))

plot_SFS=function(x) {

	SFS=ggplot(data=x[-1,], aes(x=nsite, y=Freq)) +
  	geom_bar(stat="identity")+
  	theme_classic()+
  	scale_y_continuous(expand = c(0, 0))+
  	labs(title=paste(unique(x$Pop), "- SFS"))
	   
	return(SFS)
}

plots_SFS=lapply(SFS_ls_df, function(x) plot_SFS(x))

pdf(paste(vcf_name, ".SFS.pdf", sep=""), width=15, height=40)
ggarrange(plotlist=plots_SFS, ncol=1, nrow=length(plots_SFS),
          common.legend=F)
dev.off()

# Plot fSFS
fSFS_ls_df=lapply(names(fSFS_ls_df), function(x) transform(fSFS_ls_df[[x]], pop = x))
fSFS_ls_df=lapply(fSFS_ls_df, setNames, c("nsite", "Freq", "Pop"))

plot_fSFS=function(x) {

	fSFS=ggplot(data=subset(x[-1,], Freq != 0), aes(x=nsite, y=Freq)) +
  	geom_bar(stat="identity")+
  	theme_classic()+
  	scale_y_continuous(expand = c(0, 0))+
  	labs(title=paste(unique(x$Pop), "- fSFS"))
	   
	return(fSFS)
}
	
plots_fSFS=lapply(fSFS_ls_df, function(x) plot_fSFS(x))

pdf(paste(vcf_name, ".fSFS.pdf", sep=""), width=15, height=40)
ggarrange(plotlist=plots_fSFS, ncol=1, nrow=length(plots_fSFS),
          common.legend=F)
dev.off()

