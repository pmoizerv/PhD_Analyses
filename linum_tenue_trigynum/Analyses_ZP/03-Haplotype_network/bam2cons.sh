#!/bin/bash -l
#SBATCH -A naiss2023-5-68
#SBATCH -p core -n 8
#SBATCH -J bam2consensus
#SBATCH -t 10:00:00

# Usage : 
#sbatch bam2cons.sh $1 $2 $3
# ex : sbatch bam2cons.sh lten tss1_wrd44_Lten.gff

module load bioinfo-tools ; module load bambam/1.4 ; module load python/3.10.8 ; module load biopython/1.80-py3.10.8

species=$1
gff_file=$2

for sample in `cat bam_file_$species`
do
    echo $sample

# Create one fasta file per ind, containing the 2 genes 
    bam2consensus -g $gff_file reads_$species/$sample > ${sample}_genes.fasta

# Rename the inds fasta files
    if [ $species == "lten" ]
    then
	mv ${sample}_genes.fasta ${sample/_R1_001.adapt.qc.trimm.fastq.gz.flag.bam/}_genes.fasta
	mv ${sample}_genes.fasta ${sample/_R1_001_merge.adapt.qc.trimm.flag.bam/}_genes.fasta
   else
	mv ${sample}_genes.fasta ${sample/_R1_001.adapt.qc.trimm.flag.bam/}_genes.fasta
	mv ${sample}_genes.fasta ${sample/_R1_001_merge.adapt.qc.trimm.flag.bam/}_genes.fasta
   fi
done
for sample in `cat tmp_$species`
do
    	mv ${sample}_genes.fasta ${sample/RD-1806-/}_genes.fasta
    	mv ${sample}_genes.fasta ${sample/TK-2776-/}_genes.fasta
    	mv ${sample}_genes.fasta ${sample/UC-2914-/}_genes.fasta
    	mv ${sample}_genes.fasta ${sample/SA-2062-/}_genes.fasta
done

# Create 1 file per gene containing all ind from 1 specie
python Fasta_per_gene.py --input fasta_file_$species

# Suppress the tmp files 
rm tmp_$species
for sample in `cat fasta_file_$species`
do
    rm ${sample}_genes.fasta
    rm ${sample}_named_genes.fasta
done
