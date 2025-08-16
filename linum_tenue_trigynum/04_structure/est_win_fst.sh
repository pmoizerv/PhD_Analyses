#!/bin/bash -l
#SBATCH -A snic2022-22-683
#SBATCH -J est_fst
#SBATCH -p core -n 2
#SBATCH -t 10:00:00


module load bioinfo-tools
module load vcftools

vcf=$1 # vcf file containing biallelic SNPs. 
pop1=$2
pop2=$3
win_size=$4

base_out=$(basename -s .vcf $vcf)
pop1_base=$(basename -s .txt $pop1)
pop2_base=$(basename -s .txt $pop2)

# Estimate Fst
vcftools --vcf $vcf --weir-fst-pop $pop1 --weir-fst-pop $pop2 --fst-window-size $win_size --out "fst_"$pop1_base"_"$pop2_base 

