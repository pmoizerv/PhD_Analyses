#!/bin/bash -l
#SBATCH -A snic2022-22-695
#SBATCH -J gbial
#SBATCH -p core -n 4
#SBATCH -t 3-00:00:00


module load bioinfo-tools bcftools htslib
base=$(basename -s .vcf.gz $1)
bcftools view -m2 -M2 -v snps -o ${base}.biallelic.vcf.gz $1
tabix ${base}.biallelic.vcf.gz
