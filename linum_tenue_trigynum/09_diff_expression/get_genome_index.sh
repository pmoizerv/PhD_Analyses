#!/bin/bash -l
#SBATCH -A snic2021-22-452
#SBATCH -J get_genome_index
#SBATCH -p core -n 6
#SBATCH -t 60:00:00

# This script generates genome indices using STAR. 

# Usage:
# sbatch get_genome_index.sh No_cores out_folder reference_genome.fa annotation.gtf 
# Positional arguments:
# 1. Number of cores to be used for genome generation. 
# 2. Folder to save the generated genome index. 
# 3. Reference genome in .fasta format. 
# 4. Annotation containing CDS and exons in .gtf format. 
# 5. Read length: used to estimate splice junctions database: ReadLength-1. 

module load bioinfo-tools
module load star

# Arguments
No_cores=$1
out_folder=$2
ref=$3
gtf=$4
read_length=$5

dir=$(pwd)

echo "Output will be saved to "$dir/$out_folder
mkdir -m 777 -p $dir/$out_folder

# Run STAR: genomeGenerate
echo "Running STAR: genomeGenerate"

STAR --runThreadN $No_cores \
--runMode genomeGenerate \
--genomeDir $dir/$out_folder \
--genomeFastaFiles $ref \
--sjdbGTFfile $gtf \
--sjdbOverhang $read_length
