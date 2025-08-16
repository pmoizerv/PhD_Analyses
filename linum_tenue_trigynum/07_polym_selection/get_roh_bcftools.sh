#!/bin/bash -l
#SBATCH -A snic2021-22-451
#SBATCH -J run_roh
#SBATCH -p core -n 2
#SBATCH -t 16:00:00

module load bioinfo-tools
module load BEDTools
module load vcftools
module load bcftools

# This script is used to estimate runs of homozygosity (ROH) from a *vcf.gz file. 

dir=$(pwd)
echo "output saved to $dir"

#cp $1 $SNIC_TMP

#cd $SNIC_TMP

#ls *

out_name=$(basename -s .vcf.gz $1)

# Keep only di-allelic sites with complete information
vcftools --gzvcf $1 --remove-indels --min-alleles 2 --max-alleles 2 --recode --recode-INFO-all --max-missing 1.0 --out $out_name".no_miss.biallelic_snp"

# Obtain estimates of ROH
bcftools roh -G30 --threads 10 --skip-indels -i -o $out_name".no_miss.biallelic_snp.roh.txt" -O r $out_name".no_miss.biallelic_snp.recode.vcf"

#mv *roh.txt $dir/
