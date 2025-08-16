#!/bin/bash -l

##########################################################################################################
##Mapping RNAseq data with star
##########################################################################################################

module load bioinfo-tools star
cd /proj/uppstore2019057/nobackup/pro_next/Trinity
STAR --runThreadN 4 --runMode genomeGenerate --genomeDir Ltri_ref --genomeFastaFiles /crex/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta &

R1=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-BUDrep-1/TI-2666-LTRGY-6-30-BUDrep-1_S175_L003_R1_001.fastq.gz
R2=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-BUDrep-1/TI-2666-LTRGY-6-30-BUDrep-1_S175_L003_R2_001.fastq.gz
nout=Ltri_6-30_Bud1

R1=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-BUDrep-2/TI-2666-LTRGY-6-30-BUDrep-2_S176_L003_R1_001.fastq.gz
R2=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-BUDrep-2/TI-2666-LTRGY-6-30-BUDrep-2_S176_L003_R2_001.fastq.gz
nout=Ltri_6-30_Bud2

R1=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-LEAF1/TI-2666-LTRGY-6-30-LEAF1_S171_L003_R1_001.fastq.gz
R2=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-LEAF1/TI-2666-LTRGY-6-30-LEAF1_S171_L003_R2_001.fastq.gz
nout=Ltri_6-30_Leaf1

R1=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-LEAF2/TI-2666-LTRGY-6-30-LEAF2_S172_L003_R1_001.fastq.gz
R2=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-LEAF2/TI-2666-LTRGY-6-30-LEAF2_S172_L003_R2_001.fastq.gz
nout=Ltri_6-30_Leaf2

R1=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-STEM1/TI-2666-LTRGY-6-30-STEM1_S169_L003_R1_001.fastq.gz
R2=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-STEM1/TI-2666-LTRGY-6-30-STEM1_S169_L003_R2_001.fastq.gz
nout=Ltri_6-30_Steam1

R1=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-STEM2/TI-2666-LTRGY-6-30-STEM2_S170_L003_R1_001.fastq.gz
R2=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-STEM2/TI-2666-LTRGY-6-30-STEM2_S170_L003_R2_001.fastq.gz
nout=Ltri_6-30_Steam2

R1=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-FLOrep-1/TI-2666-LTRGY-6-30-FLOrep-1_S173_L003_R1_001.fastq.gz
R2=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-FLOrep-1/TI-2666-LTRGY-6-30-FLOrep-1_S173_L003_R2_001.fastq.gz
nout=Ltri_6-30_Flo1

R1=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-FLOrep-2/TI-2666-LTRGY-6-30-FLOrep-2_S174_L003_R1_001.fastq.gz
R2=/proj/uppstore2019057/private/Linum/raw/RNASeq/TI-2666/201127_A00181_0231_AHHWYYDSXY/Sample_TI-2666-LTRGY-6-30-FLOrep-2/TI-2666-LTRGY-6-30-FLOrep-2_S174_L003_R2_001.fastq.gz
nout=Ltri_6-30_Flo2

dout=/proj/uppstore2019057/nobackup/pro_next/Trinity/
sbatch -A snic2022-22-695 -J "map" -n 10 -t 155:00:00 --wrap="module load bioinfo-tools fastp star; cd $SNIC_TMP; fastp -w 10 -i $R1 -I $R2 -o $nout.R1.fq.gz -O $nout.R2.fq.gz --detect_adapter_for_pe -h $dout$nout.html --cut_tail; STAR --runThreadN 10 --runMode alignReads --readFilesCommand gunzip -c --genomeDir /proj/uppstore2019057/nobackup/pro_next/Trinity/Ltri_ref --readFilesIn $nout.R1.fq.gz $nout.R2.fq.gz --outFileNamePrefix $dout$nout --outSAMtype BAM SortedByCoordinate --outFilterMultimapNmax 1"


##Softmasking of the geneome based on RepeatMasker/RepeatModeler
cd /proj/uppstore2019057/nobackup/anno_braker2
module load bioinfo-tools BEDTools/2.29.2

awk '{print $1"\t"$4"\t"$5}' /crex/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1_rep_Rmo.gff > X_soft.BED

sed 's/a/A/g' /crex/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta | sed 's/t/T/g'  | sed 's/c/C/g'  | sed 's/g/G/g' | sed 's/sCAf/scaf/g' > pro.fa 

bedtools maskfasta -soft -fi pro.fa -bed X_soft.BED -fo L_trigynum_v1_soft_Rmo.fasta







