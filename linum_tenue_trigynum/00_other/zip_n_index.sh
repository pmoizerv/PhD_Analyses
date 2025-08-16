#!/bin/bash -l
#SBATCH -A snic2021-22-448
#SBATCH -J zip_n_index_vcf
#SBATCH -p core -n 2
#SBATCH -t 10:00:00

# This script creates a compressed version of the vcf and indexes it. 

# Usage:
# sbatch zip_n_index_vcf.sh biallelic_snp.inv.vcf 

# Arguments:
vcf=$1

# Compress vcf file
bgzip -c $vcf > $vcf".gz"

# Index compressed vcf file
tabix -f $vcf".gz"
