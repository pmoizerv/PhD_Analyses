#!/bin/bash -l

##########################################################################################################
##Polishing
##########################################################################################################


cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/L_tri

#Mapping reads and remove duplicates
sbatch -A snic2021-22-452 mapping_X_pilon.sh
sbatch -A snic2021-22-452 --depend=afterok:25596054 -J "Pilon" -p node -C mem1TB -t 7-00:00:00 --wrap="module load bioinfo-tools Pilon; java -Xmx980G -jar /sw/bioinfo/Pilon/1.24/rackham/pilon.jar --threads 20 --genome L_trigynum_new.fa --frags Tri-6-30.bam --outdir L_trigynum_pilon1 --output L_trigynum_pilon1 --tracks --changes --vcf"

sbatch -A snic2021-22-452 -J pilo2 mapping_X_pilon2.sh
sbatch -A snic2021-22-452 --depend=afterok:25672295 -J "Pilon" -p node -C mem1TB -t 4-00:00:00 --wrap="module load bioinfo-tools Pilon; java -Xmx980G -jar /sw/bioinfo/Pilon/1.24/rackham/pilon.jar --threads 20 --genome L_trigynum_pilon1/L_trigynum_pilon1.fasta --frags Tri-6-30_pilon2.bam --outdir L_trigynum_pilon2 --output L_trigynum_pilon2 --tracks --changes --vcf"


##########################################################################################################
##Repeats
##########################################################################################################

cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/L_tri/L_trigynum_pilon2

sbatch rep_Jua.sh L_trigynum_pilon2.fasta

sbatch -A snic2022-22-683 -J "rep_ara" -p core -n 10 -t 24:00:00 --wrap="module load bioinfo-tools RepeatMasker; mkdir L_trigynum_pilon2_Ara; RepeatMasker -s -pa 10 -gff -species arabidopsis -dir L_trigynum_pilon2_Ara L_trigynum_pilon2.fasta"

sbatch -A snic2022-22-683 -J "rep_RMo" -p core -n 10 -t 24:00:00 --wrap="module load bioinfo-tools RepeatMasker; mkdir L_trigynum_pilon2_RMo; RepeatMasker -s -pa 10 -gff -lib RM_9709.ThuSep11325142022/consensi.fa.classified -dir L_trigynum_pilon2_RMo L_trigynum_pilon2.fasta"

