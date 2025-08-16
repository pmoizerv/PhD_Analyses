#!/bin/bash -l
#SBATCH -A snic2018-8-179
#SBATCH -J get_vcf_stats
#SBATCH -p core -n 8
#SBATCH -t 30:00:00

# This script is used to get summary statistics used to evaluate the reliablility of the data set. 
# The oputput includes:
# 1. Counts of SNPs and invariant sites per sample
# 2. Count of variant sites in the entire vcf
# 3. Allele frequencies for each variant
# 4. Mean depth per sample
# 5. Mean depth per site
# 6. Per-site quality score
# 7. Proportion of missing data per sample
# 8. Proportion of missing data per site
# 9. Inbreeding coefficient per sample for each population file

# Usage:
# sbatch get_vcf_stats.sh vcf_snp_inv string_pop_files pop_map_file window_size

# Arguments:
# 1= vcf_snp_inv: vcf file containing only SNPs and invariant sites, before or after filtering steps.
# 2= string_pop_files: string matching files listing in a single column samples belonging to a population. Files are expected to have the suffix *.txt.
# 3= pop_map_file: two-column file listing samples and the population they belong to, tab separated: sample_ID pop
# 4= window_size: in bp for pi analyses. 

input_vcf=$1
string_pop=$2
pop=$3
window_size=$4

base=$(basename -s .vcf.gz $input_vcf)

module load bioinfo-tools
module load GATK/4.1.4.1
module load vcftools
module load bcftools
module load rtgtools
module load BEDTools
module load samtools
module load R_packages

conda activate pixy_MF

# Get summary statistics per sample
echo "Summary statistics per sample will be saved to $base.sample_stats.out"
rtg vcfstats $input_vcf > $base".sample_stats.out"

# Get variant count from vcf file
echo "Overall variant counts will be saved as $base.variant_counts.out"
##gatk CountVariants -V $input_vcf > $base".variant_counts.out"

# Calculate the allele frequency for each variant
echo "File with Allele frequency per variant will be saved as $base.frq"
vcftools --gzvcf $input_vcf --freq2 --out $base --max-alleles 2
awk '{ print $1"\t"$2"\t"$3"\t"$4"\t"$5 }' $base".frq" > $base".frq.mod"
sed -i '1d' $base".frq.mod"
rm $base".frq"

# Calculate mean depth per sample
echo "Mean depth per sample will be saved to $base.idepth"
vcftools --gzvcf $input_vcf --depth --out $base

# Calculate mean depth per site
echo "Mean depth per site will be saved to $base.ldepth.mean"
vcftools --gzvcf $input_vcf --site-mean-depth --out $base

# Calculate per-site quality score
echo "Per-site quality score will be saved to $base.lqual"
vcftools --gzvcf $input_vcf --site-quality --out $base

# Calculate proportion of missing data per sample
echo "The proportion of missing data per sample will be saved to $base.imiss"
vcftools --gzvcf $input_vcf --missing-indv --out $base

# Calculate proportion of missing data per site
echo "The proportion of missing data per site will be saved to $base.lmiss"
vcftools --gzvcf $input_vcf --missing-site --out $base

# Estimate inbreeding coefficient (FIS) per population
for i in $string_pop*.txt
do
pop_name=$(basename -s .txt $i)
echo "FIS estimates will be saved to $base."$pop_name".het"
vcftools --gzvcf $input_vcf --keep $i --het --out $base"."$pop_name
done

# Estimate pi per population across windows
echo "Estimating pi in $window_size bp windows from $input_vcf using populations specified in $pop to $base."$window_size"bp_pi.txt"
pixy --stats pi \
--vcf $input_vcf \
--populations $pop \
--window_size $window_size \
--output_prefix $base"."$window_size"bp"
