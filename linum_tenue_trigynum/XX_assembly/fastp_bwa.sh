#!/bin/bash -l

#SBATCH -J Map
#SBATCH -p core 
#SBATCH -n 10
#SBATCH -t 56:00:00

## the inputs are:
##		- the forward read fastq file: $1				<=> Required!!
##  	- the reverse read fastq file: $2				<=> Required!!
##		- the reference for the bwa aln mapping: $3		<=> Required!!
## 		- the output name: $4							<=> Required!!
## 		- the output directory: $5							<=> Required!!


module load bioinfo-tools
module load bwa
module load samtools
module load picard/2.20.4
module load fastp


##Trimming and remove the adapter with fastp
fastp -i $1 -I $2 -o $SNIC_TMP"/R1.fq.gz" -O $SNIC_TMP"/R2.fq.gz" --detect_adapter_for_pe -h $5$4"_fastp.html" --cut_tail

## M
bwa mem -t 10 -M $3 $SNIC_TMP"/R1.fq.gz" $SNIC_TMP"/R2.fq.gz" > $SNIC_TMP"/"$4"_tmp.sam"

echo $4"_tmp.sam" > $5$4"_sum.txt"
samtools flagstat -@ 10 $SNIC_TMP"/"$4"_tmp.sam" >> $5$4"_sum.txt"

#select only the proper paired reads (Not done see https://www.biostars.org/p/69694/)
#samtools view -Sb -@ 10 -q 25 -f 0x0002 -F 0x0004 -F 0x0008 $SNIC_TMP"/"$4"_tmp.sam" > $SNIC_TMP"/"$4"_tmp.bam"

#select with mapping quality more than 25
samtools view -Sb -@ 10 -q 25 $SNIC_TMP"/"$4"_tmp.sam" > $SNIC_TMP"/"$4"_tmp.bam"

echo $4"_tmp.bam" > $5$4"_sum.txt"
samtools flagstat -@ 10 $SNIC_TMP"/"$4"_tmp.bam" >> $5$4"_sum.txt"


## Preparing the bam file (for GATK):
java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar SortSam INPUT=$SNIC_TMP"/"$4"_tmp.bam" OUTPUT=$SNIC_TMP"/"$4"sort_tmp.bam" SORT_ORDER=coordinate
java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar AddOrReplaceReadGroups INPUT=$SNIC_TMP"/"$4"sort_tmp.bam" RGID=SampleID RGLB=LANE RGPL=Illumina RGSM=$4 RGPU=ID_Barcode OUTPUT=$SNIC_TMP"/"$4"RG_tmp.bam"
java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar BuildBamIndex I=$SNIC_TMP"/"$4"RG_tmp.bam"

#mark duplicated reads

java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar MarkDuplicates I=$SNIC_TMP"/"$4"RG_tmp.bam" O=$5$4.bam M=$5$4.metrics.txt VALIDATION_STRINGENCY=SILENT REMOVE_DUPLICATES=true
java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar BuildBamIndex I=$5$4.bam


echo $5$4.bam >> $5$4"_sum.txt"
samtools flagstat -@ 10 $5$4.bam >> $5$4"_sum.txt"

