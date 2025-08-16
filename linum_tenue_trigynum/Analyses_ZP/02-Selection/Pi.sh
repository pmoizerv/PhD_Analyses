#!/bin/bash -l
#SBATCH -A naiss2023-5-68
#SBATCH -p core -n 8
#SBATCH -t 72:00:00
#SBATCH -J Pi

# This script is used to get Tajima's D  per pop

# Usage:
# sbatch Pi.sh $1
# $1 = input_vcf 

input_vcf=$1

base=$(basename -s .vcf.gz $input_vcf)

module load bioinfo-tools ; module load vcftools/0.1.16 ; module load bcftools/1.17


for pops in `cat List_pops_lten`
do

    # Estimate pi per population
    pop_name=$(basename -s .txt $pops)
    echo "estimates will be saved to" $base"."$pop_name".Pi"

    # Estimate for all pops and on all positions
    vcftools --gzvcf $1 --keep $pops --out $pops.Pi --window-pi 100000
    

done
