#!/bin/bash -l

#SBATCH -A snic2021-22-452
#SBATCH -J subset_vcf
#SBATCH -p core -n 2
#SBATCH -t 60:00:00

module load bioinfo-tools
module load bcftools
module load vcftools
module load plink

# Arguments:
vcf=$1 # vcf file contaning biallelic SNPs and invariant sites.
random_N=$2 # Name of population to analyze (just for naming purposes). 

base=$(basename -s .vcf $vcf)

# Extract vcf header
grep "^#" $vcf > $base"_header"

# Extract number of sites specified in random_N
grep -v "^#" $vcf | shuf -n $random_N > $base".sub_"$random_N".tmp.vcf"

# Sort the resulting file after randomly subsetting sites in VCF
grep -v "^#" $base".sub_"$random_N".tmp.vcf" | sort -k1,1V -k2,2g >> $base".sub_"$random_N".tmp2.vcf"

# Concatenate vcf header and vcf itself
cat $base"_header" $base".sub_"$random_N".tmp2.vcf" > $base".sub_"$random_N".vcf"

rm $base".sub_"$random_N".tmp.vcf"
rm $base".sub_"$random_N".tmp2.vcf"

# Compress vcf file
bgzip -c $base".sub_"$random_N".vcf" > $base".sub_"$random_N".vcf.gz"

# Index compressed vcf file
tabix -f $base".sub_"$random_N".vcf.gz"

