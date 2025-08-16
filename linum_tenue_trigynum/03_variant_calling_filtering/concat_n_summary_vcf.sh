#!/bin/bash -l
#SBATCH -A snic2018-8-264
#SBATCH -J concat_n_summary_vcf
#SBATCH -p core -n 4
#SBATCH -t 24:00:00

# This script is used to:
# 1- Concatenate vcf files matching string
# 2- Ouput summary statistics about vcf file
# 3- Compress the resulting vcf file
# 4- Index compressed vcf file

# Usage:
# sbatch concat_n_summary_vcf.sh string_file_names

module load bioinfo-tools
module load rtgtools
module load bcftools
module load samtools

# Arguments:
string=$1

# Create list of vcf files to be concatenated
ls $string*"vcf" > $string".vcf2concat.txt"
# Extract number of samples in vcf files for file naming
file=$(head -1 $string".vcf2concat.txt")
# Number of samples in vcf files
no_samples=$(grep "#CHROM" $file | tr "\t" "\n " | tail -n +10 | cut -f1,2 -d'_' | uniq -c | wc -l)

# Concatenate vcf files into a single one
bcftools concat --file-list $string".vcf2concat.txt" --output-type v --output $string"."$no_samples".tmp.vcf" 

# Sort resulting concatenated vcf file
grep "^#" $string"."$no_samples".tmp.vcf" > $string"."$no_samples".vcf"
grep -v "^#" $string"."$no_samples".tmp.vcf" | sort -k1,1V -k2,2g >> $string"."$no_samples".vcf"
rm $string"."$no_samples".tmp.vcf"

# Get summary statistics from concatenated vcf file per sample
rtg vcfstats $string"."$no_samples".vcf" > $string"."$no_samples".sample_stats.out"

# Compress vcf file
bgzip -c $string"."$no_samples".vcf" > $string"."$no_samples".vcf.gz"

# Index compressed vcf file
tabix -f $string"."$no_samples".vcf.gz"
