#!/bin/bash

#SBATCH -A snic2021-22-448
#SBATCH -p core 
#SBATCH -n 2
#SBATCH -t 60:00:00 
#SBATCH -J merge_reads

# This script is used to merge files with reads derived from the same DNA extract but different sequencing batches. 

# Usage: sbatch merge_reads.sh 

# Positional argument:
# 1= name of merged fastq files
# 2= file 1 to concatenate
# 3= file 2 to concatenate

module load bioinfo-tools

cat $2 $3 > $1


