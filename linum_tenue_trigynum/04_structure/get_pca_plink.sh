#!/bin/bash -l
#SBATCH -A snic2022-22-683
#SBATCH -J get_pca_plink
#SBATCH -p core -n 6
#SBATCH -t 60:00:00

# Prunning based on LD using --indep-pairwise
# window size in variant count or kilobase= 50,
# variant count to shift the window at the end of each step= 5,
# pairwise r2 threshold= 0.5, at each step, pairs of variants in the current window with squared correlation greater than the threshold are noted

module load bioinfo-tools
module load vcftools
module load plink/1.90b4.9
module load ADMIXTURE/1.3.0

snp_vcf=$1 # vcf file containing biallelic SNPs. 

# Linkage prunning
echo "Conduct linkage prunning on" $snp_vcf
plink --vcf $snp_vcf --double-id --allow-extra-chr --indep-pairwise 50 10 0.1 --out $snp_vcf"2pca"

# Execute PCA
echo "Conduct PCA by restricting the analysis to post-prunning data set in "$snp_vcf"2pca.in"
plink --vcf $snp_vcf --double-id --allow-extra-chr --extract $snp_vcf"2pca.prune.in" --make-bed --pca --out $snp_vcf"2pca"

# Modify chromosome names that are not human chromosomes names for ADMIXTURE does not accept chromosome names that are not human chromosomes. 
# Exchange the first column by 0
#awk '{$1="0";print $0}' $input_base".bim" > $input_base".bim.tmp"
#mv $input_base".bim.tmp" $input_base".bim"
