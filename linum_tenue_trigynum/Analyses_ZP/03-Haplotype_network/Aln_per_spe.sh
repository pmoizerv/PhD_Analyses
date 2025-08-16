#!/bin/bash -l
#SBATCH -A naiss2023-5-68
#SBATCH -p core -n 10
#SBATCH -J genes_aln
#SBATCH -t 72:00:00

module load bioinfo-tools ; module load  SeqKit/0.15.0 ; module load muscle/5.1 ; module load T-Coffee/11.00.8cbe486 ; module load prank/170427 ; module load MAFFT/7.407 ; module load emboss/6.6.0

for spe in Ltri Lten
do
    for gene in WRD44 #TSS1
    do	
	for typ in gene transcript cds
	do
	    # Take the complement sequence 
	    if $gene == "TSS1":
		revseq $spe/${gene}_${typ}_${spe}.fasta -reverse -complement -outseq $spe/${gene}_${typ}_${spe}_comp.fasta
		rm $spe/${gene}_${typ}_${spe}.fasta ; mv $spe/${gene}_${typ}_${spe}_comp.fasta $spe/${gene}_${typ}_${spe}.fasta
	    
	    # Select the indidivuals
	    seqkit grep -f $spe/Inds_${spe}_in_pops_list $spe/${gene}_${typ}_${spe}.fasta -o $spe/${gene}_${typ}_${spe}_not_all.fasta
	    rm $spe/${gene}_${typ}_${spe}.fasta ; mv $spe/${gene}_${typ}_${spe}_not_all.fasta $spe/${gene}_${typ}_${spe}.fasta
	    seqkit sort $spe/${gene}_${typ}_${spe}.fasta -o $spe/${gene}_${typ}_${spe}_sorted.fasta
	    rm $spe/${gene}_${typ}_${spe}.fasta ; mv $spe/${gene}_${typ}_${spe}_sorted.fasta $spe/${gene}_${typ}_${spe}.fasta
	  
	    # Aln with PRANK
	    prank -d=${spe}/${spe}_Mf_cds_inds/${gene}/${gene}_${typ}_${spe}.fasta -o=${spe}/${spe}_Mf_cds_inds/${gene}/${gene}_${typ}_${spe}_PRANK.fasta
	    # Aln with muscle 
	    muscle -align ${spe}/${spe}_Mf_cds_inds/${gene}/${gene}_${typ}_${spe}.fasta -output ${spe}/${spe}_Mf_cds_inds/${gene}/${gene}_${typ}_${spe}_MUSCLE.fasta
	    # Aln with T-COFFE
	    t_coffee -infile $spe/${gene}_${typ}_${spe}.fasta -mode mcoffee -type=dna -evaluate -output=score_ascii,aln,score_html
	    mv ${gene}_${typ}_${spe}.score_html $spe/${gene}_${typ}_${spe}.score_html.html

	done
    done
done
