#!/bin/bash -l

#SBATCH -A snic2022-22-683
#SBATCH -J prune_vcf_LD
#SBATCH -p core -n 2
#SBATCH -t 16:00:00

# Prunning based on LD using --indep-pairwise
# window size in variant count or kilobase= 50,
# variant count to shift the window at the end of each step= 5,
# pairwise r2 threshold= 0.5, at each step, pairs of variants in the current window with squared correlation greater than the threshold are noted

module load bioinfo-tools
module load vcftools
module load plink/1.90b4.9

snp_vcf=$1 # vcf file containing biallelic SNPs. 
window_size=$2 # window size in variant count or kilobas e (e.g. 50).
count_step=$3 # variant count to shift the window at the end of each step (e.g. 5). 
pairwise_r2=$4 # pairwise r2 threshold: at each step, pairs of variants in the current window with squared correlation greater than the threshold are noted (e.g. 0.5).

# Convert vcf to PLINK format
vcftools --vcf $snp_vcf --plink --out $snp_vcf".plink_form"

plink --file $snp_vcf".plink_form" --indep-pairwise $window_size $count_step $pairwise_r2 --out $snp_vcf".plink_form"
plink --file $snp_vcf".plink_form" --make-bed --allow-extra-chr --out $snp_vcf".plink_form.pruned"

