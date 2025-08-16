#!/bin/bash

#SBATCH -A naiss2023-22-129
#SBATCH -p core
#SBATCH -n 4
#SBATCH -t 60:00:00
#SBATCH -J mask_repeats

# This script is used to mask repetitive regions in vcf files
# Usage: sbatch mask_repeats_vcf.sh repeats.bed vcf masked_regions_name

module load bioinfo-tools
module load BEDTools htslib

repeats_bed=$1
vcf=$2
masked_regions_name=$3 # Just for naming purposes

base=$(basename -s .vcf.gz $vcf)

dir=$(pwd)
echo "output saved to $dir"

cp $repeats_bed $SNIC_TMP
cp $vcf $SNIC_TMP

cd $SNIC_TMP
ls *

cd $dir

echo "Remove from genome coverage files repetitive regions previously identified"
echo "bedtools intersect -a $vcf -b $repeats_bed -v -header > $base.masked_"$masked_regions_name".vcf" 
bedtools intersect -a $vcf -b $repeats_bed -v -header > $dir"/"$base".masked_"$masked_regions_name".vcf" 
bgzip $dir"/"$base".masked_"$masked_regions_name".vcf"
tabix $dir"/"$base".masked_"$masked_regions_name".vcf.gz"
cd $dir
