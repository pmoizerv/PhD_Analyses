#!/bin/bash
#SBATCH -A snic2021-22-450
#SBATCH -p core 
#SBATCH -n 4
#SBATCH -t 60:00:00 
#SBATCH -J RepeatModeler

# This script runs RepeatModeler to generate a custom library of repeats. 

# Usage: start from the current directory containing the genome fasta file and the bash script
# sbatch RepeatModeler.sh *.fa

# Argument:
# 1= genome file to mask [*.fasta]

module load bioinfo-tools 
module load RepeatModeler/1.0.11

name=$(basename -s .fa $1)

# Build repeat database: creates a database for RepeatModeler 
BuildDatabase -name $name -engine ncbi $1

# Run RepeatModeler: the raw output is directed to a working directory named RM_. ie. 
RepeatModeler -engine ncbi -pa 4 -database $name >& $name"_repmo.out"
