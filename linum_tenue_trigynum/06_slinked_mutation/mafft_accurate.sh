#!/bin/bash -l
#SBATCH -A snic2022-22-683
#SBATCH -J multi_alignment
#SBATCH -p core -n 2
#SBATCH -t 16:00:00

module load bioinfo-tools
module load MAFFT

# This script is used to obtain a multi-fasta alignment. The command "mafft-linsi" intends to create an accurate alignment (to ∼200 sequences × ∼2,000 sites).

# Positional arguments:
# 1=multifa: multi fasta file with sequences to align. 

multifa=$1
multifa_base=$(basename -s .fasta $multifa)

# Run alignment command
mafft-linsi $multifa > $multifa_base".aligned.fasta"
