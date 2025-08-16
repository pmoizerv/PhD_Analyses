#!/bin/bash -l
#SBATCH -A snic2017-7-175
#SBATCH -p core -n 6
#SBATCH -t 24:00:00
#SBATCH -J mashmap1

module load bioinfo-tools
module load BEDTools
module load gsl
module load zlib


ref_gen=$1
que_gen=$2
out_name=$3
per_id=$4

##maybe change also the -s parameter setted by defaulf on 5000

#mapping with mashmap
/proj/uppstore2019057/private/program_MF/MashMap/mashmap -r $ref_gen -q $que_gen -t 6 --perc_identity $per_id -f one-to-one -o $out_name"_p"$per_id".out"

awk '{bla=($9-$8);print bla,$0}' $out_name"_p"$per_id".out" | sort -n > $out_name"_p"$per_id"_sort.out"

rm $out_name"_p"$per_id".out"
