#!/bin/bash -l

#SBATCH -A snic2022-22-695
#SBATCH -J get_fixed_het
#SBATCH -p core -n 4
#SBATCH -t 24:00:00

module load bioinfo-tools
module load R_packages

# This script produces the parameters to obtain a folded SFS using SoFoS. 

# Usage:
# sbatch filter_vcf.sh vcf pop_map script_dir

# Positional arguments:
# 1. vcf= file with SNPs and invariant sites.

# Arguments
alt_gf=$1

# Obtain folded SFS
Rscript get_fixed_het.R $alt_gf
