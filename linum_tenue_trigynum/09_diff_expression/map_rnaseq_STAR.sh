#!/bin/bash -l
#SBATCH -A snic2021-22-448
#SBATCH -J get_genome_index
#SBATCH -p core -n 6
#SBATCH -t 60:00:00

# This script generates genome indices using STAR. 

# Usage:
# sbatch map_rnaseq_STAR.sh No_cores index_folder forward_reads reverse_reads
# Positional arguments:
# 1. Number of cores to be used for mapping.
# 2. Folder to save the generated genome index. 
# 3. Forward reads. 
# 4. Reverse reads.  
# 5. Name of the annotation used for mapping (just for naming purposes). 
# 6. Maximum number of loci the read is allowed to map to. Alignments (all of them) will be output only if the read maps to no more loci than this value (from the STAR manual). 

module load bioinfo-tools
module load star
module load samtools

# Arguments
No_cores=$1
index_folder=$2
read1=$3
read2=$4
ann_name=$5
multimap_max=$6

# Extract base to name output
base=$(basename -s _R1_001.fastq.gz $read1) 

# Run STAR: genomeGenerate
echo "Running STAR: mapping"
echo "Maping paired-end reads "$read1" and"$read2 

STAR --runThreadN $No_cores \
--genomeDir $index_folder \
--readFilesIn $read1 $read2 \
--readFilesCommand gunzip -c \
--outSAMtype BAM SortedByCoordinate \
--outReadsUnmapped Fastx \
--quantMode TranscriptomeSAM GeneCounts \
--outFilterMultimapNmax $multimap_max \
--outFileNamePrefix $base"_"$ann_name"."

# Create index for bam files
samtools index $base"_"$ann_name".Aligned.sortedByCoord.out.bam"
