#!/bin/bash -l
#SBATCH -A snic2022-22-695
#SBATCH -J merge
#SBATCH -p core -n 4
#SBATCH -t 10-00:00:00


module load bioinfo-tools
module load htslib

#bgzip -k ${1}
#tabix ${1}.gz
bcftools merge ${1} -o ${1}_merge.vcf.gz
tabix ${1}_merge.vcf.gz
