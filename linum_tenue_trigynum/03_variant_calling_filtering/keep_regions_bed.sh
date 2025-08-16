#!/bin/bash

#SBATCH -A snic2021-22-452
#SBATCH -p core 
#SBATCH -n 4
#SBATCH -t 60:00:00 
#SBATCH -J keep_regions_bed

# This script is used to keep regions of interest in vcf files
# Usage: sbatch keep_regions_bed.sh sites.vcf regions2keep.bed regions_name

module load bioinfo-tools
module load BEDTools

# Positional arguments
vcf=$1 # sites.vcf: non-compressed vcf file to subset. 
regions2keep=$2 # regions2keep.bed: genomic regions to keep in vcf file in .bed format. 
regions_name=$3 # regions_name: name of the regions to keep, just for naming purposes. 

base=$(basename -s .vcf $vcf)

echo "Keep sites from vcf file specified in bed file"
echo "bedtools intersect -a $vcf -b $regions2keep -header > $base.$regions_name.vcf" 
bedtools intersect -a $vcf -b $regions2keep -header > $base"."$regions_name".vcf" 

echo "bgzip -c $base.$regions_name.vcf > $base.$regions_name.vcf.gz" 
bgzip -c $base"."$regions_name".vcf" > $base"."$regions_name".vcf.gz" 

echo "tabix -f $base.$regions_name.vcf.gz"
tabix -f $base"."$regions_name".vcf.gz" 
