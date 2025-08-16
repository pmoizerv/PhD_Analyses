#!/bin/bash -l
#SBATCH -A snic2022-22-683
#SBATCH -J run_blastn
#SBATCH -p core -n 2
#SBATCH -t 16:00:00

module load bioinfo-tools 
module load BEDTools
module load blast

query=$1 # Sequence to use as a query. 
dir_db=$2 # Directory containing files derived from the production of a nucleotide db. 
seq_id=$3 # Identifier of sequence to be blasted. 

# Move to folder contaning files belonging to nucleotide sequences db. 
cd $dir_db
ln -s ../$query .

query_name=$(basename -s .fa $query)

blastn -query $query -db $dir_db"_db" -out "blastn_"$seq_id"_"$query_name"_"$dir_db".txt"

cp "blastn_"$seq_id"_"$query_name"_"$dir_db".txt" ../
