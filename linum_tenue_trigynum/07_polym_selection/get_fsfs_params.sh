#!/bin/bash -l
#SBATCH -A snic2021-22-452
#SBATCH -J get_fSFS_params
#SBATCH -p core -n 4
#SBATCH -t 16:00:00

module load bioinfo-tools
module load vcftools
module load R_packages

dir=$(pwd)
echo "output saved to $dir"

# This script produces the parameters to obtain a folded SFS using SoFoS. 

# Usage:
# sbatch filter_vcf.sh vcf pop_map script_dir

# Positional arguments:
# 1. vcf= file with SNPs and invariant sites.
# 2. pop_map= two-columns file listing sample names and the population they belong to. 
# 3. script_dir= directory contaning scripts relevant to these analyses (get_sfs.R and vcf2sfs.R). 

# Arguments
vcf=$1
pop_map=$2
script_dir=$3

# Extract base name of vcf file to name output. 
vcf_base=$(basename -s .vcf $vcf)

# Copy files
cp $vcf $SNIC_TMP
cp $pop_map $SNIC_TMP

# Copy the relevant R scripts
cp $script_dir/*sfs*R $SNIC_TMP

cd $SNIC_TMP
ls *

# Keep only sites with complete sites
echo "vcftools --vcf $vcf --max-missing 1.0 --recode --out $vcf_base"
vcftools --vcf $SNIC_TMP/$vcf --max-missing 1.0 --recode --out $SNIC_TMP/$vcf_base".no_miss"

# Obtain folded SFS
echo "Rscript get_sfs.R $vcf_base.no_miss.recode.vcf $pop_map"
Rscript get_sfs.R $SNIC_TMP/$vcf_base".no_miss.recode.vcf" $SNIC_TMP/$pop_map

# Get alpha and beta parameters for folded SFS
echo "Rscript get_fsfs_params.R"
Rscript $SNIC_TMP/get_fsfs_params.R

cp *fSFS.txt $dir/
cp *sofos.params $dir/
