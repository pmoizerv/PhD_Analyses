#!/bin/bash -l

#SBATCH -A snic2022-22-683
#SBATCH -J run_pixy_pop_sites_Ltri
#SBATCH -p core -n 2
#SBATCH -t 30:00:00

# This script is used to ouput estimates of pi, dxy or Fst for specific genomic regions using pixy after subsetting vcf file to only keep samples from a single population. 

# Usage:
# sbatch run_pixy_pop_sites.sh input_gzvcf stat sample_pop regions regions_name sites2keep sites2keep_name chr

# Arguments:
# 1= input_gzvcf: vcf file containing only SNPs and invariant sites, before or after filtering steps. Compressed and indexed. 
# 2= stat: stat to calculate (options: pi, dxy, fst). 
# 3= sample_pop: two-column, tab-delimited file listing sample id and its corresponding population of origin. 
# 4= regions: headerless .BED file containing regions (chrom, chromStart, chromEnd) over which to calculate summary statistics. 
# 5= regions_name: specify string to identify the name of the output. Only for naming purposes. 
# 6= sites2keep: two-column, tab-delimited file listing positions to include in the analyses. 
# 7= sites2keep_name: string to name sites included in the analysis. Just for naming purposes. 
# 8= chromosome: restrict estimates to the indicated chromosome, e.g. 'LG10' (necessary to use ''). 

input_gzvcf=$1
stat=$2
sample_pop=$3
regions=$4
regions_name=$5
sites2keep=$6
sites2keep_name=$7
#chr=$8 # e.g. 'LG10' (necessary to use '')

vcf_base=$(basename -s .vcf.gz $input_gzvcf)

module load bioinfo-tools bcftools
#module load conda/latest
#conda activate pixy_MF
module load pixy/1.2.5.beta1

echo "Estimating $stat for regions in $regions from $input_gzvcf using populations specified in $sample_pop, restricted to sites in $sites2keep"

pixy --stats $stat \
--vcf $input_gzvcf \
--populations $sample_pop \
--sites_file $sites2keep \
--bed_file $regions \
--output_prefix $vcf_base"."$regions_name"."$sites2keep_name # \
#--chromosomes $chr 
