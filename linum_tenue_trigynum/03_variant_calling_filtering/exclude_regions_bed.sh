#!/bin/bash

#SBATCH -A snic2022-22-695
#SBATCH -p core 
#SBATCH -n 4
#SBATCH -t 60:00:00 
#SBATCH -J exclude_regions_bed

# This script is used to exclude regions of interest in vcf files
# Usage: sbatch exclude_regions_bed.sh sites.vcf regions2keep.bed regions_name

module load bioinfo-tools
module load BEDTools

# Positional arguments
vcf=$1 # sites.vcf: non-compressed vcf file to subset. 
regions2ex=$2 # regions2ex.bed: genomic regions to exclude in vcf file in .bed format. 
regions_name=$3 # regions_ex: name of the regions to exclude, just for naming purposes. 

base=$(basename -s .vcf $vcf)

echo "Exclude sites from vcf file specified in bed file"
bedtools subtract -a $vcf -b $regions2ex -header > $base".no_"$regions_name".vcf" 

echo "Compress resulting vcf" 
bgzip -c $base".no_"$regions_name".vcf" > $base".no_"$regions_name".vcf.gz"  

echo "Indexing compressed files"
tabix -f $base".no_"$regions_name".vcf.gz"
