#!/bin/bash -l

#SBATCH -A snic2022-22-683
#SBATCH -J find_fixed_hets
#SBATCH -p core -n 4
#SBATCH -t 16:00:00

# This script is used to:
# 1- subset a vcf to keep samples from a single population and filter based on site missingness. 
# 2- print genotypes of ALL samples at variant sites with at least one non-reference genotype.

# It also compresses and indexes the resulting file. 
# 1- input_vcf = vcf with biallelic snps and invariant sites.
# 2- samples2keep = one-column file listing samples from the population to analyze.
# 3- miss = minimum missing data: 0 = no data missing, 1 = all sites can be missing (based on Site missingness). 

# Usage:
# sbatch find_fixed_hets.sh bial_snp.inv.vcf samples2keep miss

module load bioinfo-tools
module load bcftools
module load vcftools

# Arguments:
input_vcf=$1
samples2keep=$2
miss=$3

# Extract base to name vcf output
base_vcf=$(basename -s .vcf $input_vcf)

# Extract base to name after population in analysis
base_pop=$(basename -s .txt $samples2keep)

# Subset vcf to only keep samples from one population
bcftools view -S $samples2keep $input_vcf | bcftools filter -i "F_MISSING <" $miss > $base_vcf"."$base_pop".miss_"$miss".vcf"

# Print genotypes of ALL samples at variant sites with at least one non-reference genotype
bcftools view -i 'GT="alt"' $base_vcf"."$base_pop".miss_"$miss".vcf" -Ou | bcftools query -f'[%CHROM:%POS\t%SAMPLE\t%GT\n]' > $base_vcf"."$base_pop".miss_"$miss".alt_gt.txt"
