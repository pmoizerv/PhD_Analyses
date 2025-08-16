#!/bin/bash

#SBATCH -A snic2021-22-450
#SBATCH -p core 
#SBATCH -n 2
#SBATCH -t 02:00:00 
#SBATCH -J get_high_cov_pop

module load bioinfo-tools
module load R_packages

pop_file=$1
out_bed_name=$2

pop_file_base=$(basename -s .txt $pop_file)

cat $pop_file | while read ID
do
cat *${ID}*$out_bed_name".bed" >> $pop_file_base"."$out_bed_name".bed"
done
