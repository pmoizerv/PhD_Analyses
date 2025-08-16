#!/bin/bash

#SBATCH -A snic2022-22-695
#SBATCH -p core 
#SBATCH -n 2
#SBATCH -t 6:00:00 
#SBATCH -J reps_windows

module load bioinfo-tools
module load BEDTools

# This script uses the annotation of repetitive regions in the genome (*.fasta.out) and the index of the reference genome (*.fasta.fai) to obtain the input files to estimate the percentage of repetitive elements per window using the script reps_windows.R. 
# Usage: sbatch prep_reps_windows.sh rep_mask_out ref.fasta.fai win_size
# Output: *_all_LG_chr_start_end_name.bed: repetitive elements coordinates and name
#         *.genome.file.*bp_windows*: file listing windows of size specified in win_size using chr and size information in ref.fasta.fai

# Arguments:
rep_mask_out=$1 # annotation of the repetitive regions in the genome after running RepeatModeler + RepeatMasker (fasta.out). 
fai=$2 # index of the reference genome (obtained using samtools faidx ref.fasta). 
win_size=$3 # set the size of the window in bp. 

# Create file with repeats information
echo "Extract repetitive elements in LGs, save their coordinates [chr, start, end] and category in" $rep_mask_out

# Remove header 
sed -e '1,3d' $rep_mask_out > $rep_mask_out".no_header"
grep "HiC_scaffold" $rep_mask_out".no_header" | awk '{ print $5"\t"$6"\t"$7"\t"$11}' > $rep_mask_out".chr_start_end_name.bed"

# Create genome map file using the index of the reference genome
echo "Extract chromosome name and size from $fai" 
cut -f1,2 $fai > $fai".genome.file"

# Create windows using genome map
echo "Create windows of size $win_size bp using $fai.genome.file: saved to $fai.genome.file.$win_size""bp_windows" 
bedtools makewindows -g $fai".genome.file" -w $win_size > $fai".genome.file."$win_size"bp_windows"
