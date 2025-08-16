#!/bin/bash

#SBATCH -A snic2018-8-179
#SBATCH -p core 
#SBATCH -n 2
#SBATCH -t 06:00:00 
#SBATCH -J est_coverage_mosdepth
#SBATCH -M snowy

module load bioinfo-tools
module load samtools
module load python

# This script relies on mosdepth (https://github.com/brentp/mosdepth) to run coverage estimates, and prior to running the script, it is required to create a conda environment for mosdepth as follows:
# conda create -n mosdepth_env
# Then, install the package using the conda formula:
# conda install mosdepth

source activate mosdepth_env
conda activate mosdepth_env

# Usage:
# sbatch est_coverage_mosdepth.sh bam_file window_size map_qual path/to/plot-dist.py
# Arguments:
bam=$1 # 1. Alignment file for which to calculate depth (*bam)
window=$2 # 2. Window size used for mean and median coverage [--by in mosdepth]
mq=$3 # 3. Mapping quality threshold: reads with a mapping quality less than this are ignored [--mapq in mosdepth]
dir=$4 # 4. Directory where the script plot-dist.py is saved

# Used base name to name output files
out=$(basename -s .bam $bam)

echo "Calculating mean depth for windows of size" $window "bp, mapping quality threshold ="$mq
mosdepth --no-per-base --by $window --mapq $mq $out".mean_"$window"bp" $bam 

echo "Calculating median depth for windows of size" $window "bp , mapping quality threshold ="$mq
mosdepth --no-per-base --by $window --mapq $mq --use-median $out".median_"$window"bp" $bam 

# Location of script used to plot cummulative coverage per chromosome
echo "Plotting cummulative mean coverage"
python $dir"/"plot-dist.py --output $out".mean_"$window".mosdepth.global.dist.html" ./$out".mean_"$window".mosdepth.global.dist.txt"

echo "Plotting cummulative median coverage"
python $dir"/"plot-dist.py --output $out".median_"$window".mosdepth.global.dist.html" ./$out".median_"$window".mosdepth.global.dist.txt"

echo "Decompress output files recording coverage per" $window "bp windows"
gzip -d $out".mean_"$window".regions.bed.gz"
gzip -d $out".median_"$window".regions.bed.gz"
