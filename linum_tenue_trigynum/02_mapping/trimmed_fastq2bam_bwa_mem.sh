#!/bin/bash -l

#SBATCH -J Map
#SBATCH -p core 
#SBATCH -n 10
#SBATCH -t 60:00:00
#SBATCH -A snic2018-8-264

module load bioinfo-tools
module load bwa
module load samtools
module load picard/2.20.4
module load fastp

dir=$(pwd)
echo "output saved to $dir"

# Usage: sbatch trimmed_fastq2bam_bwa_mem.sh reference_genome trimmed_fastq_R1 trimmed_fastq_R2 skip_quality_lower

## Arguments: 
## 1= The reference for the bwa mem mapping		
## 2= The forward trimmed reads fastq file		
## 3= The reverse trimmed read fastq file
## 4= Skip alignments with MAPQ smaller than this value

cp $1 $SNIC_TMP
cp $2 $SNIC_TMP
cp $3 $SNIC_TMP

cd $SNIC_TMP
ls *

# Index reference genome 
bwa index -a bwtsw $1 
samtools faidx $1
java -jar /sw/apps/bioinfo/picard/2.10.3/milou/picard.jar CreateSequenceDictionary R=$1 O=$1.dict 

file_name=$(basename -s .fastq.gz $2) 
base=$(basename -s _R1_001.adapt.qc.trimm.fastq.gz $2)
Base=$(echo "$base" | cut -c 9-)

## Map the read to the reference using bwa mem (relaxed of 1/3):
bwa mem -t 10 -M $1 $2 $3 > $file_name"_tmp.sam"

echo $file_name"_tmp.sam" > $file_name"_sum.txt" 
samtools flagstat -@ 10 $file_name"_tmp.sam" >> $file_name"_sum.txt" 

#select only the proper paired reads and with mapping quality >= 25 (-q)
# -f: only include reads with all  of the FLAGs in INT present: 0x0002: proper paired 
#samtools view -Sb -@ 10 -f 0x0002 -q 20 $file_name"_tmp.sam" > $file_name"_tmp.bam" 
samtools view -Sb -@ 10 -f 0x2 -q $4 $file_name"_tmp.sam" > $file_name"_tmp.bam" 

echo $file_name"_tmp.bam" >> $file_name"_sum.txt"
samtools flagstat -@ 10 $file_name"_tmp.bam" >> $file_name"_sum.txt"


## Preparing the bam file (for GATK):
java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar SortSam INPUT=$file_name"_tmp.bam" OUTPUT=$file_name"sort_tmp.bam" SORT_ORDER=coordinate 
java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar AddOrReplaceReadGroups INPUT=$file_name"sort_tmp.bam" RGID=$Base RGLB=$Base.lib RGPL=Illumina RGSM=$Base RGPU=$Base.unit VALIDATION_STRINGENCY=LENIENT OUTPUT=$file_name"RG_tmp.bam" 
java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar BuildBamIndex I=$file_name"RG_tmp.bam" 
 
#mark duplicated reads

java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar MarkDuplicates I=$file_name"RG_tmp.bam" O=$file_name.bam M=$file_name.metrics.txt VALIDATION_STRINGENCY=SILENT REMOVE_DUPLICATES=true
java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar BuildBamIndex I=$file_name.bam


echo $file_name.bam >> $file_name"_sum.txt" 
samtools flagstat -@ 10 $file_name.bam >> $file_name"_sum.txt"

ls *

cp $file_name".bam" $dir/ 
cp $file_name".bai" $dir/
cp $file_name".metrics.txt" $dir/
cp $file_name"_sum.txt" $dir/ 

cd $dir
