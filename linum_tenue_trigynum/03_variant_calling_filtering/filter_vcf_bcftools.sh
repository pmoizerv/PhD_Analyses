#!/bin/bash -l
#SBATCH -A snic2021-22-452
#SBATCH -J vcf_filtering
#SBATCH -p core -n 4
#SBATCH -t 16:00:00

module load bioinfo-tools
module load bcftools
module load rtgtools

# This script filters vcf files using bcftools. 

# Usage:
# sbatch filter_vcf.sh vcf filt qual min_depth max_depth miss

# Positional arguments:
# 1. vcf file with SNPs and invariant sites.
# 2. filter code: unique identifier of filtering protocol. 
# 3. Minimum quality score required for a site to be kept (based on Site quality).
# 4. Minimun number of reads that should be mapped to keep sites (based on Variant mean depth).
# 5. Maximum number of reads that should be mapped to keep sites (based on Variant mean depth).
# 6. Minimum missing data: 0= no data missing, 1= all sites can be missing (based on Site missingness). 

# Arguments
# Compressed vcf file containing SNPs and invariant sites.
vcf=$1
# Filter code (unique identifier of filtering protocol).
filt=$2
# Minimum quality score required for a site to be kept (based on Site quality).
qual=$3
# Minimun number of reads that should be mapped to keep sites (based on Variant mean depth).
min_depth=$4
# Maximum number of reads that should be mapped to keep sites (based on Variant mean depth).
max_depth=$5
# Minimum missing data: 0= allow totally missing, 1= no missing data allowed (based on Site missingness). 
miss=$6

# Extract base name of vcf file to name output. 
vcf_base=$(basename -s .vcf $vcf)

# Apply first filter using bcftools.
echo "Filtering step 01 " > $vcf_base.$filt".sample_stats_steps.out"
echo "bcftools filter -i 'QUAL > $qual & F_MISSING < $miss'" $vcf >> $vcf_base.$filt".sample_stats_steps.out"
bcftools filter -i "QUAL > $qual & F_MISSING < $miss" $vcf > $vcf_base.$filt".step_01.vcf"

# Get summary statistics from first filtering step.
echo "After bcftools filter -i 'QUAL > $qual & F_MISSING < $miss'" $vcf >> $vcf_base.$filt".sample_stats_steps.out"
rtg vcfstats $vcf_base.$filt".step_01.vcf" >> $vcf_base.$filt".sample_stats_steps.out"

# Apply second filter.
echo "Filtering step 02 " >> $vcf_base.$filt".sample_stats_steps.out"
echo "bcftools filter -i 'AVG(FMT/DP) > $min_depth & AVG(FMT/DP) < $max_depth'" $vcf_base.$filt".step_01.vcf" >> $vcf_base.$filt".sample_stats_steps.out"
bcftools filter -i "AVG(FMT/DP) > $min_depth & AVG(FMT/DP) < $max_depth" $vcf_base.$filt".step_01.vcf" > $vcf_base.$filt".step_02.vcf"

# Get summary statistics from first filtering step.
echo "After bcftools filter -i 'AVG(FMT/DP) > $min_depth & AVG(FMT/DP) < $max_depth'" $vcf >> $vcf_base.$filt".sample_stats_steps.out"
rtg vcfstats $vcf_base.$filt".step_02.vcf" >> $vcf_base.$filt".sample_stats_steps.out"

# Remove file that resulted after first filtering steps
rm $vcf_base.$filt".step_01.vcf"

# Rename file after second filter
mv $vcf_base.$filt".step_02.vcf" $vcf_base.$filt".vcf"

# Compress vcf file
bgzip -c $vcf_base.$filt".vcf" > $vcf_base.$filt".vcf.gz"

# Index compressed vcf file
tabix -f $vcf_base.$filt".vcf.gz"
