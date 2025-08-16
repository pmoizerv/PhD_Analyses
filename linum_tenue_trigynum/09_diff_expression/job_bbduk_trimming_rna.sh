#!/bin/bash

#SBATCH -A snic2021-22-448
#SBATCH -p core 
#SBATCH -n 2 
#SBATCH -t 20:00:00 
#SBATCH -J AdapterQCTrimming

module load bioinfo-tools
module load bbmap/38.61b

# This script performs adapter and quality trimming on RNA seq reads using bbduk from BBMap.
# Input: raw paired-end reads in fastq.gz format and adapters.fa file downloaded from the BBMap GitHub 
# https://github.com/BioInfoTools/BBMap/blob/master/resources/adapters.fa
# Output: reads with removed adaptors and primers, and low per base sequence quality. 

# Usage:
# sbatch job_bbduk_trimming_rna.sh fastq_R1 fastq_R2 adapters
# Arguments:
fastq_R1_raw=$1 # 1. fastq_R1: raw reads R1, fastq
fastq_R2_raw=$2 # 2. fastq_R2: raw reads R2, fastq
adapt=$3 # 3. adapt: file listing PCR primers and illumina adapters
minl=$4 # 4. minlength: reads shorter than this after trimming will be discarded. Pairs will be discarded if both are shorter. Suggestion: 50. 
minq=$4 # 5. minq: regions with average quality below this will be trimmed in both ends. Suggestion: 30. 

# Extract base name to create the corresponding output file
fastq_R1=$(basename -s .fastq.gz $fastq_R1_raw)
fastq_R2=$(basename -s .fastq.gz $fastq_R2_raw)

# Create output file
touch $fastq_R1.adapt.qc.trimm.fastq.gz
touch $fastq_R2.adapt.qc.trimm.fastq.gz

bbduk.sh in1=$fastq_R1_raw in2=$fastq_R2_raw \
ref=$adapt out1=$fastq_R1.adapt.qc.trimm.fastq.gz out2=$fastq_R2.adapt.qc.trimm.fastq.gz \
k=21 \
mink=11 \
ktrim=r \
minlength=$minl \
qtrim=rl trimq=20 \
hdist=1 tbo tpe
