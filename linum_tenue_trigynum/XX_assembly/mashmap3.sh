#!/bin/bash -l
#SBATCH -A snic2017-7-175
#SBATCH -p core -n 10
#SBATCH -t 48:00:00
#SBATCH -J mashmap

module load bioinfo-tools
module load BEDTools
module load R_packages

in_ref=$1
in_pre=$2
in_mash=$3
nn=$4 
out_name=$5

#quick summary for mashmap
awk 'BEGIN {OFS="\t"} {print $7,$9,$10}' $in_mash | bedtools sort | bedtools merge > $out_name".bed"

Rscript mashmap3.R $in_ref $in_pre $out_name".bed" $nn $out_name 

rm $out_name".bed"

