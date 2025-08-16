#!/bin/bash -l
#SBATCH -A naiss2023-5-68
#SBATCH -p core -n 8
#SBATCH -t 72:00:00
#SBATCH -J TajimaD_per_pop

# This script is used to get Tajima's D  per pop

# Usage:
# sbatch Tajima_per_pop.sh input_vcf $2 $3

# Arguments:
# 1= input_vcf: vcf file containing only SNPs and invariant sites, before or after filtering steps.
# $2 = input_vcf filtered for 4 fold pos 
# $3 = input_vcf filtered for 0 fold pos 

input_vcf=$1

base=$(basename -s .vcf.gz $input_vcf)

module load bioinfo-tools ; module load vcftools/0.1.16 ; module load bcftools/1.17

    
for pops in `cat List_pops`

do

    # Estimate Tajima's D per population
    pop_name=$(basename -s .txt $pops)
    echo "estimates will be saved to" $base"."$pop_name".tajimaD"

    # Estimate for all pops and on all positions
    vcftools --gzvcf $input_vcf --keep $pops --out $base"."$pop_name.0fold --TajimaD 100000
    vcftools --gzvcf $2 --keep $pops --out $pops.4fold.TajimaD --TajimaD 100000
    vcftools --gzvcf $3 --keep $pops --out $pops.0fold.TajimaD --TajimaD 100000

done
