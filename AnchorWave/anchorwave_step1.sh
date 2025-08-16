#!/bin/bash -l

#SBATCH -A project_name
#SBATCH -J anchor_cds_algn
#SBATCH -p core -n 3
#SBATCH -t 6:00:00

module load bioinfo-tools
module load AnchorWave

# Parse input arguments
gff_file=$1
ref_file=$2
quer_file=$3


anchorwave gff2seq -i ${ref_file} -r ${gff_file}.gff -o ${ref_file}_long_cds.fasta
minimap2 -x splice -t 3 -k 12 -a -p 0.4 -N 20 ${ref_file}.fasta ${ref_file}_long_cds.fasta > ${ref_file}.sam
minimap2 -x splice -t 3 -k 12 -a -p 0.4 -N 20 ${quer_file}.fasta ${ref_file}_long_cds.fasta > ${quer_file}.sam
