#!/bin/bash -l
#SBATCH -A naiss2023-22-129
#SBATCH -J get_snp_inv_vcf
#SBATCH -p core -n 8
#SBATCH -t 17:00:00

# This script is used to select SNPs and invariant sites from a vcf file containing all sites.

# It also compresses and indexes the resulting file.
# 1- Complete vcf file in compressed format (vcf). You can use full path

# Usage:
# sbatch get_snp_inv_vcf.sh complete_vcf_file_full_path

module load bioinfo-tools
module load vcftools
module load bcftools
module load BEDTools
module load rtgtools
module load htslib

# Arguments:
DIR=$(pwd)

input_vcf=$(basename $1)

mkdir $SNIC_TMP/pana/

ln -s $1 $SNIC_TMP/pana/

cd $SNIC_TMP/pana/

base=$(basename -s .vcf.gz $input_vcf)

# Steps to extract and prepare header
zcat $input_vcf | grep -n -m 1 "#CHROM" > $input_vcf"_header"
pos_h=$(awk '{split($1,bla,":");print bla[1]}' $input_vcf"_header")

# Select SNPs and invariant sites only
zcat $input_vcf | awk -v pos_h=$pos_h 'BEGIN{
    OFS="\t";
}
NR<=pos_h {
    print $0;
    next;
}
 {if($5=="A" || $5=="T" || $5=="C" || $5=="G" || $5==".") { if($4=="A" || $4=="T" || $4=="C" || $4=="G" || $4==".") { print $0}}}' > $base".biallelic_snp.inv.tmp.vcf"

cd $DIR

# Sort resulting concatenated vcf file
grep "^#" $SNIC_TMP/pana/$base".biallelic_snp.inv.tmp.vcf" > $base".biallelic_snp_2.inv.vcf"
grep -v "^#" $SNIC_TMP/pana/$base".biallelic_snp.inv.tmp.vcf" | sort -k1,1V -k2,2g >> $base".biallelic_snp_2.inv.vcf"
rm $SNIC_TMP/pana/$base".biallelic_snp.inv.tmp.vcf"

# Get summary statistics from concatenated vcf file per sample
rtg vcfstats $base".biallelic_snp_2.inv.vcf" > $base".biallelic_snp_2.inv.sample_stats.out"

# Compress vcf file
bgzip -c $base".biallelic_snp_2.inv.vcf" > $base".biallelic_snp_2.inv.vcf.gz"

# Index compressed vcf file
tabix -f $base".biallelic_snp_2.inv.vcf.gz"
