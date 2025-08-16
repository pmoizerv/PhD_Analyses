#!/bin/bash -l
#SBATCH -A snic2022-22-683
#SBATCH --depend=afterok:33019694
#SBATCH -J get_snp_inv_vcf
#SBATCH -p core -n 8
#SBATCH -t 16:00:00

# This script is used to select SNPs and invariant sites from a vcf file containing all sites.

# It also compresses and indexes the resulting file.
# 1- Complete vcf file in uncompressed format (vcf)

# Usage:
# sbatch get_snp_inv_vcf.sh complete_vcf_file

module load bioinfo-tools
module load vcftools
module load bcftools
module load BEDTools
module load rtgtools

# Arguments:
input_vcf=$1

base=$(basename -s .vcf $input_vcf)

# Steps to extract and prepare header
grep -n -m 1 "#CHROM" $input_vcf > $input_vcf"_header"
pos_h=$(awk '{split($1,bla,":");print bla[1]}' $input_vcf"_header")

# Select SNPs and invariant sites only 
awk -v pos_h=$pos_h 'BEGIN{
    OFS="\t";
}
NR<=pos_h {
    print $0;
    next;
}
 {if($5=="A" || $5=="T" || $5=="C" || $5=="G" || $5==".") { if($4=="A" || $4=="T" || $4=="C" || $4=="G" || $4==".") { print $0}}}' $input_vcf > $base".biallelic_snp.inv.tmp.vcf"

# Sort resulting concatenated vcf file
grep "^#" $base".biallelic_snp.inv.tmp.vcf" > $base".biallelic_snp.inv.vcf"
grep -v "^#" $base".biallelic_snp.inv.tmp.vcf" | sort -k1,1V -k2,2g >> $base".biallelic_snp.inv.vcf"
rm $base".biallelic_snp.inv.tmp.vcf"

# Get summary statistics from concatenated vcf file per sample
rtg vcfstats $base".biallelic_snp.inv.vcf" > $base".biallelic_snp.inv.sample_stats.out"

# Compress vcf file
bgzip -c $base".biallelic_snp.inv.vcf" > $base".biallelic_snp.inv.vcf.gz"

# Index compressed vcf file
tabix -f $base".biallelic_snp.inv.vcf.gz"
