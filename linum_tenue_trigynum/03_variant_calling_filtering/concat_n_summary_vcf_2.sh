#!/bin/bash -l

#SBATCH -A snic2022-22-683
#SBATCH -J concat_n_summary_vcf
#SBATCH -p core -n 4
#SBATCH -t 24:00:00

# This script is used to:
# 1- Concatenate vcf files listed in file
# 2- Ouput summary statistics about vcf file
# 3- Compress the resulting vcf file
# 4- Index compressed vcf file

# Usage:
# sbatch concat_n_summary_vcf.sh file_names2concat

module load bioinfo-tools
module load rtgtools
module load bcftools
module load samtools

# Arguments:
list_vcfs=$1 # One-column file with the names of vcf to concatenate. 
out_name=$2 # Prefix of concatenated vcf. 

# Number of samples in vcf files
no_samples=$(grep "#CHROM" $file | tr "\t" "\n " | tail -n +10 | cut -f1,2 -d'_' | uniq -c | wc -l)

# Concatenate vcf files into a single one
bcftools concat --file-list $list_vcfs --output-type v --output $out_name"."$no_samples".tmp.vcf"

# Sort resulting concatenated vcf file
grep "^#" $out_name"."$no_samples".tmp.vcf" > $out_name"."$no_samples".vcf"
grep -v "^#" $out_name"."$no_samples".tmp.vcf" | sort -k1,1V -k2,2g >> $out_name"."$no_samples".vcf"
rm $out_name"."$no_samples".tmp.vcf"

# Get summary statistics from concatenated vcf file per sample
rtg vcfstats $out_name"."$no_samples".vcf" > $out_name"."$no_samples".sample_stats.out"

# Compress vcf file
bgzip -c $out_name"."$no_samples".vcf" > $out_name"."$no_samples".vcf.gz"

# Index compressed vcf file
tabix -f $out_name"."$no_samples".vcf.gz"
