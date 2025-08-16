#!/bin/bash -l
#SBATCH -A snic2021-22-448
#SBATCH -J get_sfs
#SBATCH -p core -n 4
#SBATCH -t 30:00:00

# This script runs the Rscript get_sfs.R that uses vcf2sfs.R to obtain SFS from vcf

# Usage:
# sbatch run_get_sfs.sh biallelic_snp.inv.vcf pop_map_file

# Positional arguments:
# 1. biallelic_snp.inv.vcf= vcf file containing only biallelic SNPs and invariant sites for all populations to be analyzed (not compressed). 
# 2. pop_map_file= a two-columns file listing samples in vcf in the order they appear in the vcf file in the first column, and the population they belong to in the second column. 
# 3. max_missing= filter based on missing data. Values ranging from 0 to 1: 0= keep all sites, 1= keep only sites with complete information. 

module load bioinfo-tools
module load R_packages
module load vcftools

# Positional arguments:
vcf=$1 
pop_map=$2
max_missing=$3

# Extract file name string
file=$(basename -s .vcf $vcf)

# Subset based on missing data
vcftools --vcf $vcf --max-missing $max_missing --recode --out $file".max_miss_"$max_missing

# Run get_sfs.R to obtain SFS and fSFS
Rscript get_sfs.R $file".max_miss_"$max_missing".recode.vcf" $pop_map
