#!/bin/bash -l
#SBATCH -A naiss2023-5-68
#SBATCH -J fDPAD
#SBATCH -p core -n 2
#SBATCH -t 18:00:00

# Usage : sbatch filter_DP_DP4_x_bcftools.sh /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/02-Ltrig_to_Ltrig/ltri_pops.100.biallelic_snp.inv.filter_no_sib_01.masked_reps_lusi.masked_high_cov_1.5x_50.vcf /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/02-Ltrig_to_Ltrig/AB /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/02-Ltrig_to_Ltrig/ 0.9 8 200 0.4 0.6

module load bioinfo-tools


vcf_file=$1
out_prefix=$2
script_dir=$3
per_miss=$4
minDP=$5
maxDP=$6
minAB=$7
maxAB=$8

#vcf_file=/proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/02-Ltrig_to_Ltrig/ltri_pops.100.biallelic_snp.inv.filter_no_sib_01.masked_reps_lusi.masked_high_cov_1.5x_50.vcf
#out_prefix=/proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/02-Ltrig_to_Ltrig/AB
#script_dir=/proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/02-Ltrig_to_Ltrig/
#per_miss=0.9
#minDP=8
#maxDP=200
#minAB=0.4
#maxAB=0.6


############

vcf_awk=bla
report=$out_prefix"_sum.txt"


cd $SNIC_TMP

grep -n -m 1 "#CHROM" $vcf_file > $vcf_awk"_header"
#head $vcf_awk"_header"
pos_h=$(awk '{split($1,bla,":");print bla[1]}' $vcf_awk"_header")
n_ind=$(tr '\t' '\n' < $vcf_awk"_header" | wc -l)
n_ind_r=$(echo "$n_ind-9" | bc)
max_miss=$(echo "scale=0; (($n_ind_r*$per_miss)+0.5)/1" | bc)
echo $pos_h $n_ind $n_ind_r $max_miss

echo "Input VCF:" > $report
grep -v "^#" $vcf_file | awk '{if($5==".") {inv+=1} if($5=="A") {A_ALT+=1} if($5=="C") {C_ALT+=1} if($5=="T") {T_ALT+=1} if($5=="G") {G_ALT+=1}} END {print "Inv="inv" SNPs="A_ALT+C_ALT+T_ALT+G_ALT" A_ALT="A_ALT" T_ALT="T_ALT" C_ALT="C_ALT" G_ALT="G_ALT}' >> $report

awk -v pos_h=$pos_h 'BEGIN{
    OFS="\t";
}
NR<=pos_h {
    print $0;
    next;
}
 {if($5=="A" || $5=="T" || $5=="C" || $5=="G" || $5==".") { if($4=="A" || $4=="T" || $4=="C" || $4=="G" || $4==".") { print $0}}}'  $vcf_file > $vcf_awk"_unfilt_inv_bial.vcf"

awk -f $script_dir"filter_DP_miss_inv.awk" -v n_ind=$n_ind -v max_miss=$max_miss -v minDP=$minDP -v maxDP=$maxDP -v pos_h=$pos_h $vcf_awk"_unfilt_inv_bial.vcf" > $vcf_awk"_m"$per_miss".vcf" 

echo "After DP filter (min "$minDP", max "$maxDP", % missing "$per_miss"):" >> $report
grep -v "^#" $vcf_awk"_m"$per_miss".vcf"  | awk '{if($5==".") {inv+=1} if($5=="A") {A_ALT+=1} if($5=="C") {C_ALT+=1} if($5=="T") {T_ALT+=1} if($5=="G") {G_ALT+=1}} END {print "Inv="inv" SNPs="A_ALT+C_ALT+T_ALT+G_ALT" A_ALT="A_ALT" T_ALT="T_ALT" C_ALT="C_ALT" G_ALT="G_ALT}' >> $report

awk -f $script_dir"filter_DP4_bcf_inv.awk" -v n_ind=$n_ind -v max_miss=$max_miss -v minAB=$minAB -v maxAB=$maxAB -v pos_h=$pos_h $vcf_awk"_m"$per_miss".vcf"  > $vcf_awk"_m2.vcf" 

echo "After DP4 filter (min "$minDP", max "$maxDP", % missing "$per_miss"):" >> $report
grep -v "^#" $vcf_awk"_m2.vcf" | awk '{if($5==".") {inv+=1} if($5=="A") {A_ALT+=1} if($5=="C") {C_ALT+=1} if($5=="T") {T_ALT+=1} if($5=="G") {G_ALT+=1}} END {print "Inv="inv" SNPs="A_ALT+C_ALT+T_ALT+G_ALT" A_ALT="A_ALT" T_ALT="T_ALT" C_ALT="C_ALT" G_ALT="G_ALT}' >> $report

mv $vcf_awk"_m2.vcf" $out_prefix".vcf"


