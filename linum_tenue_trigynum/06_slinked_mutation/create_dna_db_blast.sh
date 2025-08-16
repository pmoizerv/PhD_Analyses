#!/bin/bash -l
#SBATCH -A snic2022-22-683
#SBATCH -J create_dna_db_blast
#SBATCH -p core -n 2
#SBATCH -t 16:00:00

module load bioinfo-tools 
module load BEDTools
module load blast

genomefasta=$1 # Genome to create db from, in .fasta format.
db_name=$2 # Name for database, following the quotation format '"db_name"'.
blast_out=$3 # Name for output file.

# Extract base name of fasta to create folder for blast db
fasta_base=$(basename -s .fasta $genomefasta)

# Create folder named after assembly name
mkdir $fasta_base
cd $fasta_base

# Link to genome assembly
ln -s ../$genomefasta .

# Create db based on genome assembly
makeblastdb -in $genomefasta -parse_seqids -title $db_name -dbtype nucl -out $blast_out

# test='"value.txt"'
