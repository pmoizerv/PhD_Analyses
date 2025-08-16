#!/bin/bash -l

#I trim the reads with fastp and I map them with hisat2. I use all the samples used by Juanita merged. The region selected is LG10:38326515-38784012, Is the 260 kbp region with a 1Mbp on both sides. (S-locus accordorgin to the article is LG10:38426515-38684012).

##done on Uppmax
####Index the reference
cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes

##indexing reference
module load bioinfo-tools HISAT2/2.2.1

ref=/proj/uppstore2019057/private/Linum/Lt_thrum_v1/assembly/nuclear/REF_LA_me_pol_v1_noThrips.fa
ln -s $ref .
hisat2-build REF_LA_me_pol_v1_noThrips.fa REF_LA_me_pol_v1_noThrips_hisat2.idx

cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes
dir_out="/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes/S_locus_hisat/"
ref=/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes/REF_LA_me_pol_v1_noThrips_hisat2.idx
#original LG10:38426515-38684012
region=LG10:38326515-38784012

for r1 in $(ls /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/analyses_jgv/10_differential_expression/01_mapping/candidate_slocus_augustus/reference_LG_38to39Mb_augustus_multi_map_Nmax_01/*_R1_001.fastq.gz)
do
    r2=$(echo $r1 | sed s/R1\_/R2\_/g)
    out=$(echo $r1 | rev | cut -d "/" -f 1 | rev | cut -d "." -f 1)
    echo $out
    sbatch -A snic2022-22-695 -t 60:00:00 fastq2hisat.sh $r1 $r2 $ref $out $dir_out $region
done

dir_out="/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes/S_locus_hisat2/"
mkdir $dir_out
ref=/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes/REF_LA_me_pol_v1_noThrips_hisat2.idx
#original LG10:38426515-38684012
region=LG10:38326515-38784012

for r1 in $(ls /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/analyses_jgv/10_differential_expression/01_mapping/*_R1_001.fastq.gz)
do
    r2=$(echo $r1 | sed s/R1\_/R2\_/g)
    out=$(echo $r1 | rev | cut -d "/" -f 1 | rev | cut -d "." -f 1)
    echo $out
    sbatch -A snic2022-22-695 -t 60:00:00 fastq2hisat.sh $r1 $r2 $ref $out $dir_out $region
done


cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes
module load bioinfo-tools samtools BEDTools R_packages StringTie/2.1.4 TransDecoder/5.5.0

ln -s /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes/S_locus_hisat/SF-2227-Lten* /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes/S_locus_hisat2/.
samtools merge All_together.bam S_locus_hisat2/*bam


## Annotation with StringTie & Transdecoder
#The solution to the problem could be to get the transcripts with StringTie and predict the protein with TransDecoder version 5.7.0.


cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes
module load bioinfo-tools samtools BEDTools R_packages StringTie/2.1.4

bam_in=All_together.bam
anno=/proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional.gff
ref=/proj/uppstore2019057/private/Linum/Lt_thrum_v1/assembly/nuclear/REF_LA_me_pol_v1_noThrips.fa
out_name=All_pro57

stringtie -o $out_name"_merged.gtf" -p 4 -G $anno $bam_in 

##transdecoder
/sw/bioinfo/TransDecoder/5.7.0/rackham/util/gtf_genome_to_cdna_fasta.pl $out_name"_merged.gtf" $ref > $out_name"_transcripts.fasta" 
/sw/bioinfo/TransDecoder/5.7.0/rackham/util/gtf_to_alignment_gff3.pl $out_name"_merged.gtf" > $out_name"_merged.gff3"
/sw/bioinfo/TransDecoder/5.7.0/rackham/TransDecoder.LongOrfs -m 50 -t $out_name"_transcripts.fasta" 
/sw/bioinfo/TransDecoder/5.7.0/rackham/TransDecoder.Predict -t $out_name"_transcripts.fasta" 
/sw/bioinfo/TransDecoder/5.7.0/rackham/util/cdna_alignment_orf_to_genome_orf.pl \
     $out_name"_transcripts.fasta.transdecoder.gff3" \
     $out_name"_merged.gff3" \
     $out_name"_transcripts.fasta" > $out_name"_Stringtie_transdecoder.gff3"


################################################################################################################################
#create new ref IN L. tenue 230805
cd /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build

cp /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional.gff /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff

#INDELG1
grep STRG.25 /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes/All_pro57_Stringtie_transdecoder.gff3 >> /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff

#INDELG2
grep 'INDEL[G-M]00000000002' indel_manual_annotation_augustus_RNA-Seq_reformat_functional.gff >> /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff
#grep INDELG00000000002 indel_manual_annotation_augustus_RNA-Seq_reformat_functional.gff >> /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff
#grep INDELM00000000002 indel_manual_annotation_augustus_RNA-Seq_reformat_functional.gff >> /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff

#TSS1
grep STRG.40 /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/check_Slocus_genes/All_pro57_Stringtie_transdecoder.gff3 >> /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff


###################
#######get longest isoform

module load bioinfo-tools AGAT
cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/longest_isoform
/proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional.gff


agat_sp_keep_longest_isoform.pl -gff /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional.gff --output rc3_longest.gff

LITEG00000052185
rem=(LITEM00000140852 LITEM00000140862)
#remove
grep -v LITEM00000140852 rc3_longest.gff > tmp1.gff
grep -v LITEM00000140862 tmp1.gff > tmp2.gff

#add
grep LITEM00000140851 /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff >> tmp2.gff

grep LITEM00000140860 /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff >> tmp2.gff

awk '$3=="gene"' /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff | grep STRG.25^LG10^- >> tmp2.gff
grep STRG.25.1.p1 /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff >> tmp2.gff

grep 'INDEL[G-M]00000000002' /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff >> tmp2.gff

#awk '$3=="gene"' /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff | grep STRG.28^LG10^ >> tmp2.gff
#grep STRG.28.1.p1 /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff >> tmp2.gff

awk '$3=="gene"' /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff | grep STRG.40^LG10^- >> tmp2.gff
grep STRG.40.1.p1 /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff >> tmp2.gff

#awk '$3=="gene"' /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff | grep STRG.41^LG10^ >> tmp2.gff
#grep STRG.41.1.p1 /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder.gff >> tmp2.gff

cp tmp2.gff /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder_longest.gff 	
 	