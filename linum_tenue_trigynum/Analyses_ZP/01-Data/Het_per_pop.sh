#!/bin/bash -l
#SBATCH -A naiss2023-5-68
#SBATCH -p core -n 8
#SBATCH -J run_het_per_pop
#SBATCH -t 10:00:00

module load bioinfo-tools
module load vcftools

# $1 = the filtered vcf of Ltri
# $2 = the filtered vcf of Lten
# $3 = the intital vcf of Ltri
# $4 = the intital vcf of Lten

# Usage : sbatch Het_per_pop.sh $1 $2 $3 $4

# calculate Fis for all populations sampled, after filtering 
# Ltrigynum 
for nb in 01 03 04 06 07 08 10 11 
do 
    vcftools --gzvcf 01-Ltrig_to_Ltrig/Repeat_Masking_Ltrig/0.15_0.85/$1 --out 01-Ltrig_to_Ltrig/Repeat_Masking_Ltrig/0.15_0.85/Fis_per_pop/pop_${nb}_0.15_0.85_aft --keep Ltri_pop_$nb --het 
done

# Ltenue
for nb in 06 08 17 21 23 26 32 34
do 
    vcftools --gzvcf 02-Lten_to_Lten/0.15_0.85/$2 --out 02-Lten_to_Lten/0.15_0.85/Fis_per_pop/pop_${nb}_0.15_0.85_aft --keep lten_pop_$nb --het 
done

# for comparison, do the same on the original file

# Ltrigynum
for nb in 04 03 01 06 07 08 10 11 
do 
    vcftools --gzvcf Repeat_Masking_Ltrig/$3 --out Repeat_Masking_Ltrig/pop_${nb}_bef --keep Ltri_pop_$nb --het
done

# Ltenue
for nb in 04 03 01 06 07 08 10 11 
do 
    vcftools --gzvcf 02-Lten_to_Lten/$4 --out 02-Lten_to_Lten/pop_${nb}_bef --keep lten_pop_$nb --het
done
