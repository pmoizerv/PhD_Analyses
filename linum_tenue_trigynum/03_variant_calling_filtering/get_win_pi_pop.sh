#!/bin/bash -l

#SBATCH -A snic2022-22-683
#SBATCH -J get_win_pi_pop
#SBATCH -p core -n 4
#SBATCH -t 30:00:00

# This script is used to get windowed estimates of pi per population. 

# Usage:
# sbatch get_vcf_stats.sh vcf_snp_inv pop_map_file window_size

# Positional arguments:
# 1= vcf_snp_inv: vcf file containing only SNPs and invariant sites, before or after filtering steps.
# 2= pop_map_file: two-column file listing samples and the population they belong to, tab separated: sample_ID pop
# 3= window_size: in bp for pi analyses. 

input_vcf=$1
pop_map_file=$2
window_size=$3

base=$(basename -s .vcf.gz $input_vcf)

module load bioinfo-tools
conda activate pixy_MF

# Estimate pi per population across windows
echo "Estimating pi in $window_size bp windows from $input_vcf using populations specified in" $pop_map_file "to $base."$window_size"bp_pi.txt"
pixy --stats pi \
--vcf $input_vcf \
--populations $pop_map_file \
--window_size $window_size \
--output_prefix $base"."$window_size"bp"
