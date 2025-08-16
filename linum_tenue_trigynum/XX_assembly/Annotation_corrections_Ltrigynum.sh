#!/bin/bash -l

#############################
##create the gff with indelg2 and wdr44 different from L. tenue. 

module load bioinfo-tools samtools blat AGAT

cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/longest_isoform/


samtools faidx /crex/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1_maskplastid.fasta chr_10 > Ltri_chr10.fa
ris="Ltri_add.gtf"
rm $ris

##to do two times (one ofr each gene)
#gen="INDELG00000000002"
gen="INDELM00000000002"
strand="+"
genid="indelg2"
traid="indelm2"
#gen="STRG.40.1.p1"

# to remove g_67006	anno1.g68174.t1
gen="LITEM00000140853"
strand="+"
genid="wdr44g"
traid="wdr44m"

#########################

grep $gen /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder_longest.gff | awk '{if($3=="CDS"){print $1":"$4"-"$5}}' > tmp1.txt

##check the alignment
rm tmp2.txt
for i in $(cat tmp1.txt)
do
	echo $i
	samtools faidx /proj/uppstore2019057/private/Linum/Lt_thrum_v1/assembly/nuclear/REF_LA_me_pol_v1_noThrips.fa $i > tmp.fa
	blat Ltri_chr10.fa tmp.fa -q=dna -out=blast9 blast.out
	s1=$(grep -v "^#" blast.out | awk '{print $9; exit}')
	e1=$(grep -v "^#" blast.out | awk '{print $10; exit}')
	grep -v "^#" blast.out
	cat tmp.fa
	samtools faidx /crex/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1_maskplastid.fasta chr_10:$s1-$e1
	echo "$s1,$e1" >> tmp2.txt

done


#correct by hand tmp2.txt
# indelg2 30479284 -> 30479285
# wdr44 30613925 -> 30613887
#add gene and trascript

s1=$(head -n 1 tmp2.txt | cut -d ',' -f 1)
e1=$(tail -n 1 tmp2.txt | cut -d ',' -f 2)
echo -e "chr_10\tfraca\tgene\t$s1\t$e1\t1\t$strand\t0\t$genid" >> $ris
echo -e "chr_10\tfraca\ttranscript\t$s1\t$e1\t1\t$strand\t0\t$traid" >> $ris

##add all the CDS
for i in $(cat tmp2.txt)
do
	s1=$(echo $i | cut -d ',' -f 1)
	e1=$(echo $i | cut -d ',' -f 2)
	echo -e "chr_10\tfraca\tCDS\t$s1\t$e1\t1\t$strand\t0\ttranscript_id $traid; gene_id $genid;" >> $ris
done


#############################################################################################
##Get new annotation L. trigynum removing unsupported genes in the S-locus and adding the indelg2, wdr44

cd /proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/

#awk '{if($3=="transcript" && $1=="chr_10" && ($4>=30470881 && $4<=30677915 || $5>=30470881 && $5<=30677915)) {print $9}}' /proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/Ltri_Rmo_UTR.gtf
#awk '{if($3=="gene" && $1=="chr_10" && ($4>=30470881 && $4<=30677915 || $5>=30470881 && $5<=30677915)) {print $9}}' /proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/Ltri_Rmo_UTR.gtf

rem_gen_tr=(g_66978 g_66982 g_66983 g_66986 g_66987 g_66988 g_66990 g_66995 g_66997 g_67000 g_67001 g_67007 g_79300 g_67009 g_67010 g_67012 g_67013 g_67014 g_67015 g_67016 g_67017 g_67019 anno1.g68144.t1 anno1.g68146.t1 anno1.g68150.t1 anno1.g68151.t1 anno1.g68154.t1 anno1.g68155.t1 anno1.g68156.t1 anno2.g53068.t1 anno1.g68158.t1 anno1.g68163.t1 anno1.g68165.t1 anno1.g68168.t1 anno1.g68169.t1 anno2.g53071.t1 anno1.g68175.t1 anno2.g53074.t1 anno1.g68177.t1 anno1.g68178.t1 anno2.g53075.t1 anno1.g68180.t1 anno1.g68181.t1 anno1.g68182.t1 anno1.g68183.t1 anno1.g68184.t1 anno1.g68185.t1 anno1.g68187.t1  anno2.g53076.t1 anno1.g68190.t1 g_67006 anno1.g68174.t1)

cp Ltri_Rmo_UTR.gtf Ltri_Rmo_UTR_Slocus_OK.gtf

for i in "${rem_gen_tr[@]}"
do
  grep -v $i Ltri_Rmo_UTR_Slocus_OK.gtf > tmp1.gtf
  mv tmp1.gtf Ltri_Rmo_UTR_Slocus_OK.gtf
  echo $i" Done."
done

cat /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/longest_isoform/Ltri_add.gtf >> Ltri_Rmo_UTR_Slocus_OK.gtf


##get longest
agat_sp_keep_longest_isoform.pl -gff /proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/Ltri_Rmo_UTR_Slocus_OK.gtf --output Ltri_Rmo_UTR_Slocus_OK_longest.gtf &

##check protein 
agat_sp_extract_sequences.pl -g /proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/Ltri_Rmo_UTR_Slocus_OK.gtf -f /crex/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1_maskplastid.fasta --protein --output Ltri_Rmo_UTR_Slocus_OK_protein.fa &


