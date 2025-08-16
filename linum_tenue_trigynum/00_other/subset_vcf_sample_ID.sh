#!/bin/bash -l

#SBATCH -A snic2022-22-683
#SBATCH -J subset_vcf_sample_ID
#SBATCH -p core -n 2
#SBATCH -t 10:00:00

# This script is used to subset a vcf file to only keep samples listed in the sample_ID file. 

module load bioinfo-tools
module load vcftools

# Positional arguments
vcf=$1 # non-compressed vcf file to subset
sample_ID=$2 # one-column file with sample ID
out_suffix=$3 # suffix used to rename vcf after subsetting

file_name=$(basename -s .vcf $vcf)

echo "Keeping individuals listed in "$sample_ID
vcftools --vcf $vcf --keep $sample_ID --recode --out $file_name"."$out_suffix
