#!/bin/bash -l

#SBATCH -A naiss2023-22-129
#SBATCH -J anchor_cds_algn
#SBATCH -p core -n 10
#SBATCH -t 7-00:00:00

module load bioinfo-tools
module load AnchorWave
module load python/3.10.8 perl_modules/5.26.2 R_packages/4.1.1

gff_ref=$1
ref_fasta=$2
anchor_fasta=$3 #anchor sequence file. (output from the gff2seq command)
ref_sam=$4
query_sam=$5
query_fasta=$6

anchorwave genoAli -i ${gff_ref} -as ${anchor_fasta} -r ${ref_fasta} -a ${query_sam} -ar ${ref_sam} -s ${query_fasta} -n out.anchors -o out.maf -f out_anchor.f.maf -IV > out.log # This is without translocation rearrangement while with inversions. If you dont wan't inversions, do not use the -IV arg
