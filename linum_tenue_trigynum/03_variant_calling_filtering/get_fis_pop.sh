#!/bin/bash -l

#SBATCH -A snic2022-22-683
#SBATCH -J get_vcf_stats
#SBATCH -p core -n 4
#SBATCH -t 30:00:00

# This script is used to get inbreeding coefficient per sample for each population file. 

# Usage:
# sbatch get_vcf_stats.sh input_vcf pop_file

# Arguments:
# 1= input_vcf: vcf file containing only SNPs and invariant sites, before or after filtering steps.
# 2= pop_file: one-column file listing samples from one population. 

input_vcf=$1
pop_list=$2

base=$(basename -s .vcf.gz $input_vcf)

module load bioinfo-tools
module load vcftools

# Estimate inbreeding coefficient (FIS) per population
pop_name=$(basename -s .txt $pop_list)

echo "FIS estimates will be saved to" $base"."$pop_name".het"
vcftools --gzvcf $input_vcf --keep $pop_list --het --out $base"."$pop_name
