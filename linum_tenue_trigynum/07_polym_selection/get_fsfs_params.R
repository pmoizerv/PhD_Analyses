#!/usr/bin/Rscript

# This script is used to estimate the parameters alpha and beta that are used to rescalate fSFS using SoFoS (https://github.com/CartwrightLab/SoFoS).
# The parameters are estimated using the mean and variance of the distribution. 
# Since the script calls all files matching the string "fSFS.txt", it is run from the same location where the files to be analyzed are. 

# Usage: Rscript get_fsfs_params.R

# Input: 
# 1- Folded SFS obtained from a non-polarized VCF file, including only complete sites. 
# Output: 
# 1- Output files with prior values used by SoFoS: alpha and beta estimated using the mean and variance of the distribution.. 

# Read fSFS files as tables
sfs_list=sort(list.files(pattern="fSFS.txt$"))
sfs_list=grep("no_miss", sfs_list, value=T)
sfs=sapply(sfs_list, FUN=read.table, header=T, stringsAsFactors=FALSE, na.strings="NA", simplify=F)

# Keep only the first rows, that represent the folded SFS
fsfs=lapply(sfs, function(x) head(x, n=nrow(x-1)/2))

# Extract SFS as a vector
fsfs=lapply(fsfs, function(x) as.vector(as.numeric(x$Freq)))

# Transform counts into proportions
fsfs_prop=lapply(fsfs, function(x) as.numeric(x/sum(x)))

# Define estBetaParams to get alpha and beta using the mean and variance of the values in the distribution
estBetaParams=function(x){
  mu=mean(x)
  var=var(x)
  alpha=((1 - mu) / var - 1 / mu) * mu ^ 2
  beta=alpha * (1 / mu - 1)
  return(params_out=cbind(alpha, beta))
}

# Apply the function to all quantiles estimates derived from the SFS to get alpha and beta parameters of the distribution
fsfs_params=lapply(fsfs_prop, FUN=estBetaParams)

# Save estimates to .txt files
lapply(names(fsfs_params), function(x) {
 x1=fsfs_params[[x]]
 write.table(x1, file=paste0(getwd(),'/', x, '.sofos.params'), col.names=F, quote=F, row.names=F)
})
