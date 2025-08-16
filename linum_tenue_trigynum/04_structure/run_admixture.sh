#!/bin/bash -l
#SBATCH -A snic2022-22-695
#SBATCH -J run_admixture
#SBATCH -p core -n 12
#SBATCH -t 120:00:00

module load bioinfo-tools
module load ADMIXTURE/1.3.0

input_bed=$1 # bef file after LD pruning 
K=$2 # Likely number of ancestral populations
bootstrap=$3

input_base=$(basename -s .bed $input_bed) 

# Run admixture
admixture --cv -B$bootstrap $input_bed $K > $input_base"_log"${K}".out"
