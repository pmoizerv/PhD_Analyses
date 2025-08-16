#!/bin/bash -l
#SBATCH -A snic2017-7-175
#SBATCH -p core -n 2
#SBATCH -t 12:00:00
#SBATCH -J mashmap

module load bioinfo-tools
module load BEDTools
module load MUMmer/3.23
module load samtools
module load R_packages

ref_gen=$1
que_gen=$2
in_mash=$3
out_name=$4
n_rig=$5
dir_out=$6

mkdir $dir_out

nA=$(bc <<< " ((${SLURM_ARRAY_TASK_ID}-1)*$n_rig)+1")
nB=$(bc <<< " ${SLURM_ARRAY_TASK_ID}*$n_rig")

#echo $nA" "$nB
sed -n "$nA,$nB p" $in_mash > $SNIC_TMP"/"$out_name"_"${SLURM_ARRAY_TASK_ID}

dir_script=$( pwd )

cd $SNIC_TMP

rm $out_name"_ref.fa"
rm $out_name"_que.fa"
touch $out_name"_ref.fa"
touch $out_name"_que.fa"

while IFS= read -r line
do
	#sorted
	r_c=$( echo $line | cut -d " " -f 7 )
	r_s=$( echo $line | cut -d " " -f 9 )
	r_e=$( echo $line | cut -d " " -f 10 )

	q_c=$( echo $line | cut -d " " -f 2 )
	q_s=$( echo $line | cut -d " " -f 4 )
	q_e=$( echo $line | cut -d " " -f 5 )

	echo $r_c:$r_s-$r_e" "$q_c:$q_s-$q_e
	#create fasta files
	samtools faidx $ref_gen $r_c:$r_s-$r_e > $out_name"_tm_ref.fa"
	samtools faidx $que_gen $q_c:$q_s-$q_e > $out_name"_tm_que.fa"

	#mummer alignment
	nucmer --maxmatch -D 10 -g 200 -l 10 -p $out_name"_tm" $out_name"_tm_ref.fa" $out_name"_tm_que.fa"

	#1-to-1 global alignment not allowing rearrangements
	delta-filter -g $out_name"_tm.delta" > $out_name"_tm2.delta"
	#this exec it is copied from the mugsy https://sourceforge.net/projects/mugsy/
	/proj/uppstore2019057/private/program_MF/delta2maf $out_name"_tm2.delta" > $out_name"_tm2.maf"

	#this one not need to be sorted since it should be uniq
	#if the alignment is reverse is not a problem since maf is already changed but better to keep track of it.
	cat $out_name"_tm2.maf" >> $out_name".maf"

	#convert maf to fasta
	awk -v r_c=$r_c -v r_s=$r_s '/^a/{getline; print ">"r_c":"r_s+$3"-"r_s+$3+$4-1" "$5; print $7}' $out_name"_tm2.maf" >> $out_name"_ref.fa"
	awk -v q_c=$q_c -v q_s=$q_s '/^a/{getline; getline; print ">"q_c":"q_s+$3"-"q_s+$3+$4-1" "$5; print $7}' $out_name"_tm2.maf" >> $out_name"_que.fa"	

done < $out_name"_"${SLURM_ARRAY_TASK_ID}

grep ">" $out_name"_ref.fa" | sed 's/-/ /' | sed 's/:/ /' | sed 's/>//' > $out_name"_ref"
grep ">" $out_name"_que.fa" | sed 's/-/ /' | sed 's/:/ /' | sed 's/>//' > $out_name"_que"
paste $out_name"_ref" $out_name"_que" > $out_name"_tab.txt"

Rscript $dir_script"/"mashmap2.R $out_name"_ref.fa" $out_name"_que.fa" $out_name

cp $out_name"_tab.txt" $dir_out$out_name"_"${SLURM_ARRAY_TASK_ID}"_tab.txt"
cp $out_name".fa" $dir_out$out_name"_"${SLURM_ARRAY_TASK_ID}".fa"
cp $out_name".maf" $dir_out$out_name"_"${SLURM_ARRAY_TASK_ID}".maf"

