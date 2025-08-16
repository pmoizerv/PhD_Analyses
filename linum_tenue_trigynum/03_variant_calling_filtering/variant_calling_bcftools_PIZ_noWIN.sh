#!/bin/bash -l
#SBATCH -A snic2022-22-683
#SBATCH -J variant_calling_bcf
#SBATCH -p core -n 6
#SBATCH -t 10-00:00:00

# This script calls variants with BCFTools.

# Usage:
# sbatch variant_calling.sh reference_genome [.fasta/ .fa] list_bam [one-col file] list_sample [one-col file]
# Positional arguments:
# 1. Reference genome in fasta format (--fasta-reference in frebayes)
# 2. List of bam files to be processed in the analysis (--bam-list in freebayes), one-column file
# 3. Output suffix name

module load bioinfo-tools
module load bcftools

no_samples=$(wc -l $2)
No_samples=$(echo $no_samples | awk '{print $1}')

# Arguments
ref=$1
bam_list=$2
output=$3

# var='LG10:0-1000000'
# Var=${var/:/_}
# VAR=${Var/-/_}


# Run bcftools
echo "Running frebayes for bam files listed in $bam_list"



cd /proj/uppstore2019057/nobackup/Lperenne_genome/04_results/variant_calling

# --annotate: DP= genotype depth, DP4= 1. forward ref alleles, 2. reverse ref, 3. forward non-ref, 4. reverse non-ref alleles.
# -f: format fields for the vcf: GQ= genotype quality, GP= genotype probability.


mkdir $SNIC_TMP/pana/
bcftools mpileup -f $ref -b $bam_list --annotate FORMAT/DP,FORMAT/DP4 | bcftools call -m -Oz -f GQ,GP -o $SNIC_TMP/pana/$output"."$No_samples".bcf.vcf"
cp $SNIC_TMP/pana/* /proj/uppstore2019057/nobackup/Lperenne_genome/04_results/variant_calling/
