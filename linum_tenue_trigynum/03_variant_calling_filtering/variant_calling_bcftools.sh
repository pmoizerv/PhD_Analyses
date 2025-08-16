#!/bin/bash -l
#SBATCH -A snic2021-22-448
#SBATCH -J variant_calling_bcf
#SBATCH -p core -n 6
#SBATCH -t 60:00:00

# This script calls variants with BCFTools.

# Usage:
# sbatch variant_calling.sh reference_genome [.fasta/ .fa] list_bam [one-col file] list_sample [one-col file]
# Positional arguments:
# 1. Reference genome in fasta format (--fasta-reference in frebayes)
# 2. List of bam files to be processed in the analysis (--bam-list in freebayes), one-column file
# 3. Restrict analysis to window (--region in freebayes, e.g. LG1:10000000-11000000)
# 4. Output suffix name

module load bioinfo-tools
module load bcftools

no_samples=$(wc -l $2)
No_samples=$(echo $no_samples | awk '{print $1}')

# Arguments
ref=$1
bam_list=$2
window=$3
output=$4

# var='LG10:0-1000000'
# Var=${var/:/_}
# VAR=${Var/-/_}

echo "Chromosomes splitted into $window bp windows"
window_name=$window
Window_name=${window_name/|/_}
Window_name=${Window_name/:/_}
Window_Name=${Window_name/-/_}

# Run bcftools
echo "Running frebayes for bam files listed in $bam_list"
echo "Running frebayes for window $Window_Name"

# --annotate: DP= genotype depth, DP4= 1. forward ref alleles, 2. reverse ref, 3. forward non-ref, 4. reverse non-ref alleles. 
# -f: format fields for the vcf: GQ= genotype quality, GP= genotype probability. 

bcftools mpileup -f $ref -b $bam_list -r $window --annotate FORMAT/DP,FORMAT/DP4 | bcftools call -m -Oz -f GQ,GP -o $output"."$Window_Name"."$No_samples".bcf.vcf"
