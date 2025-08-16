#!/bin/bash -l

#SBATCH -J Map_X_pilon
#SBATCH -p core 
#SBATCH -n 10
#SBATCH -t 48:00:00

module load bioinfo-tools
module load bwa
module load samtools
module load picard/2.20.4
module load fastp

out_dir="/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/L_tri/"

cd $SNIC_TMP

##Trimming and remove the adapter with fastp
fastp -i /proj/uppstore2019057/private/Linum/raw/WGS/TK-2776/210401_A00605_0205_AHYCHCDSXY/Sample_TK-2776-Tri-6-30/TK-2776-Tri-6-30_S172_L003_R1_001.fastq.gz -I /proj/uppstore2019057/private/Linum/raw/WGS/TK-2776/210401_A00605_0205_AHYCHCDSXY/Sample_TK-2776-Tri-6-30/TK-2776-Tri-6-30_S172_L003_R2_001.fastq.gz -o R1.fq -O R2.fq --detect_adapter_for_pe -h fastp.html --cut_tail


fastp -i /proj/uppstore2019057/private/Linum/raw/WGS/TK-2776/210618_A00605_0235_BHG7YMDSX2/Sample_TK-2776-Tri-6-30/TK-2776-Tri-6-30_S78_L002_R1_001.fastq.gz -I /proj/uppstore2019057/private/Linum/raw/WGS/TK-2776/210618_A00605_0235_BHG7YMDSX2/Sample_TK-2776-Tri-6-30/TK-2776-Tri-6-30_S78_L002_R2_001.fastq.gz -o R1a.fq -O R2a.fq --detect_adapter_for_pe -h fastp.html --cut_tail

cat R1a.fq >> R1.fq
cat R2a.fq >> R2.fq

## Map the read to the reference using bwa mem:
bwa mem -t 10 -M $out_dir"L_trigynum_pilon1/L_trigynum_pilon1.fasta" R1.fq R2.fq | samtools sort -@ 10 -O BAM -o tmp.bam -

samtools index tmp.bam
samtools flagstat tmp.bam > $out_dir"mapping_X_pilon_stat.txt"


## Preparing the bam file (for GATK):
java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar SortSam INPUT=tmp.bam OUTPUT=sort_tmp.bam SORT_ORDER=coordinate
java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar AddOrReplaceReadGroups INPUT=sort_tmp.bam RGID=SampleID RGLB=LANE RGPL=Illumina RGSM=Illu RGPU=ID_Barcode OUTPUT=RG_tmp.bam
java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar BuildBamIndex I=RG_tmp.bam

#mark duplicated reads

java -Xmx60g -jar /sw/apps/bioinfo/picard/2.20.4/rackham/picard.jar MarkDuplicates I=RG_tmp.bam O=$out_dir"Tri-6-30_pilon2.bam" M=metrics.txt VALIDATION_STRINGENCY=SILENT REMOVE_DUPLICATES=true

samtools index $out_dir"Tri-6-30_pilon2.bam"

