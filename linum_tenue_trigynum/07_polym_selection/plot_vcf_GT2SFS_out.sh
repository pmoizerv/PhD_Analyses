#!/bin/bash -l

#SBATCH -A snic2022-22-683
#SBATCH -J plot_vcf_GT2SFS_out
#SBATCH -p core -n 2
#SBATCH -t 30:00:00

# This script plots the SFS estimated using the script vcf_GT2SFS.sh

# Usage:
# sbatch plot_vcf_GT2SFS_out.sh string_vcf_GT2SFS_out

# Positional arguments:
# 1. string_vcf_GT2SFS_out = string matching output files produced by vcf_GT2SFS.sh: *tab.txt, *SFS_unfold.txt, SFS_fold.txt. 
# 2. out_prefix = string used to name output. 

module load bioinfo-tools
module load R_packages

# Positional arguments:
match_string=$1
output_prefix=$2

# Re-write *SFS_unfold.txt into a one-column file

ls $match_string* | grep "SFS_unfold.txt" > $match_string"_files_SFS_unfold.txt"

cat $match_string"_files_SFS_unfold.txt" | while read uSFS
do
out=$(basename -s .txt ${uSFS})
tr -s ' '  '\n' < ${uSFS} > ${out}.t.txt
done

# Re-write *SFS_fold.txt into a one-column file

ls $match_string* | grep "SFS_fold.txt" > $match_string"_files_SFS_fold.txt"

cat $match_string"_files_SFS_fold.txt" | while read fSFS
do
out=$(basename -s .txt ${fSFS})
tr -s ' '  '\n' < ${fSFS} > ${out}.t.txt
done

# Run script to obtain SFS plots
Rscript plot_vcf_GT2SFS_out.R $output_prefix
