#!/bin/bash -l
#SBATCH -A snic2022-22-683
#SBATCH -J create_windows_vc
#SBATCH -p core -n 1
#SBATCH -t 01:00:00

# This script creates windows to facilitate variant calling by the spliting of each chromosome

# Usage:
# sbatch create_windows_vc.sh (1) reference_genome_index (2) window_size 

# Positional arguments:
# 1. Index of reference genome in fai format 
# 2. Region window size (integer in bp) 

module load bioinfo-tools
module load freebayes/1.3.2
module load python

ref_index=$1
window=$2

echo "Creating regions for analyses of window size = $window bp from file $ref_index"

python /sw/bioinfo/freebayes/1.3.2/rackham/scripts/fasta_generate_regions.py $ref_index $window > $ref_index.$window"bp.win"

echo "Creating list of chromosomes in $ref_index.$window""bp.win"

cut -f 1 $ref_index > $ref_index".chr.txt"
sed -i 's/$/:/g' $ref_index".chr.txt"

echo "Create files with chromosome name listing $window bp windows"

cat $ref_index".chr.txt" | \
while read CHR; do
    grep ${CHR} $ref_index.$window"bp.win" >> ${CHR}"."$window"bp.win"
done

echo "Remove : from windows file names"
find . -name "*bp.win" | while read f; do mv -v "$f" "$(echo "$f" | sed -e 's/://' - )"; done
