#!/bin/bash -l
#SBATCH -A naiss2023-5-68
#SBATCH -p core -n 8
#SBATCH -t 48:00:00
#SBATCH -J vcf_indexinf

# Usage = sbatch Index_vcf.sh

module load bioinfo-tools ; module load vcftools/0.1.16 ; module load bcftools/1.17

# Sort and compress the new vcf
 # Ltri
bcftools sort 01-Ltrig_to_Ltrig/Repeat_Masking_Ltrig/0.15_0.85/ltri_pops.100.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_ltri.masked_high_cov_1.5x_50_AB_0.15_0.85.vcf -Oz -o 01-Ltrig_to_Ltrig/Repeat_Masking_Ltrig/0.15_0.85/ltri_pops.100.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_ltri.masked_high_cov_1.5x_50_AB_0.15_0.85.vcf.gz
 # Lten
bcftools sort 02-Lten_to_Lten/0.15_0.85/lten_pops.LG_all.124.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_lten.masked_high_cov_1.5x_50_AB_0.15_0.85.vcf -Oz -o 02-Lten_to_Lten/0.15_0.85/lten_pops.LG_all.124.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_lten.masked_high_cov_1.5x_50_AB_0.15_0.85.vcf.gz

# Index the new vcf - needed to run pixy's script
 # Ltri
bcftools index -t 01-Ltrig_to_Ltrig/Repeat_Masking_Ltrig/0.15_0.85/ltri_pops.100.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_ltri.masked_high_cov_1.5x_50_AB_0.15_0.85.vcf.gz
 # Lten
bcftools index -t 02-Lten_to_Lten/0.15_0.85/lten_pops.LG_all.124.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_lten.masked_high_cov_1.5x_50_AB_0.15_0.85.vcf.gz
