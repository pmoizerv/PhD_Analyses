#!/bin/bash

#SBATCH -A snic2018-8-179
#SBATCH -p core 
#SBATCH -n 4
#SBATCH -t 10:00:00 
#SBATCH -J RG_bam
#SBATCH -M snowy

module load bioinfo-tools
module load picard

# This script is used to add read read groups to bam files. Renamed *bam files are saved to *flag.bam. 
# Usage:
# sbatch rename_group_bam.sh bam
# 1= bam: trimmed reads mapped to the reference genome, in bam format. 

out=$(basename -s .bam $1)
base=$(basename -s .adapt.qc.trimm.bam $1)
Base=$(echo "$base" | cut -c 9-)

java -jar $PICARD_ROOT/picard.jar AddOrReplaceReadGroups \
I=$1 \
O=$out.flag.bam \
RGID=$Base \
RGLB=$Base.lib \
RGPL=Illumina \
RGPU=$Base.unit \
RGSM=$Base \
VALIDATION_STRINGENCY=LENIENT
