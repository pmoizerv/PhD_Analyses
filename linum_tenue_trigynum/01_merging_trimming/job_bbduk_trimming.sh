#!/bin/bash

#SBATCH -A snic2018-8-302 
#SBATCH -p core 
#SBATCH -n 2 
#SBATCH -t 20:00:00 
#SBATCH -J AdapterQCTrimming

module load bioinfo-tools
module load bbmap/38.61b

# This script performs adapter and quality trimming using bbduk from BBMap.
# Input: raw paired-end reads in fastq.gz format and adapters.fa file downloaded from the BBMap GitHub 
# https://github.com/BioInfoTools/BBMap/blob/master/resources/adapters.fa
# Output: reads with removed adaptors and primers, and low per base sequence quality. 

# Usage:
# sbatch job_bbduk_trimming.sh fastq_R1 fastq_R2 adapters
# Arguments:
# 1. fastq_R1: raw reads R1, fastq
# 2. fastq_R2: raw reads R2, fastq
# 3. adapters: file listing PCR primers and illumina adapters

# Extract base name to create the corresponding output file
fastq_R1=$(basename -s .fastq.gz $1)
fastq_R2=$(basename -s .fastq.gz $2)

# Create output file
touch $fastq_R1.adapt.qc.trimm.fastq.gz
touch $fastq_R2.adapt.qc.trimm.fastq.gz

bbduk.sh in1=$1 in2=$2 ref=$3 out1=$fastq_R1.adapt.qc.trimm.fastq.gz out2=$fastq_R2.adapt.qc.trimm.fastq.gz k=21 rcomp=t mink=11 ktrim=r minlen=50 trimq=20 qtrim=rl hdist=1 tbo tpe
