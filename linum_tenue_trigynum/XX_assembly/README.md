# Assembly post-production  

Pipelines and scripts used to clean the *L. trigynum* assembly received by [NGI](https://ngisweden.scilifelab.se/). Briefly, the PacBio HiFi reads has been assembled by [IPA](https://github.com/PacificBiosciences/pbipa) and scaffolded using Hi-C data with [3D-DNA](https://aidenlab.org/assembly/manual_180322.pdf).  
Here is outlined:  

- Alignment between *L. tenue* and *L. trigynum*.  
- Correction of *L. trigynum* assembly.  
- Polishing with [Pilon](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0112963).  
- Detection of Repeats with [RepeatMasker/RepeatModeler](https://www.repeatmasker.org/).  
- Annotation with [Braker](https://github.com/Gaius-Augustus/BRAKER) and [TSEBRA](https://github.com/Gaius-Augustus/TSEBRA).  


# [MashMap](https://github.com/marbl/MashMap)/[nucmer](http://mummer.sourceforge.net/manual/#nucmer) pipeline  
This pipeline aligns two genomes. First, It perform an alignment based on kmer with [MashMap](https://github.com/marbl/MashMap). Second, for each chunk aligned with MashMap it aligns it with [nucmer](http://mummer.sourceforge.net/manual/#nucmer). It creates a new fasta file with the same number of bp of the reference. The bp where there is an alignment with the query genome are changed, the others bp coded like "n". To run the pipeline you need to copy all the **mashmap1.sh**,**mashmap2.sh**,**mashmap3.sh**,**mashmap2.R**,**mashmap3.R** in your working directory.   

## Example run    
```
samtools faidx Lt_thrum_p0.fa
samtools faidx Lt_pin_p0.fa

ref=/proj/uppstore2018025/nobackup/Lino/mashlz/ref/Lt_thrum_p0.fa
que=/proj/uppstore2018025/nobackup/Lino/mashlz/ref/Lt_pin_p0.fa

sbatch -A snic2017-7-174 mashmap1.sh $ref $que Lt_thrum_p0_VS_pin_p0 85

wc -l Lt_thrum_p0_VS_pin_p0_p85_sort.out
#14803 Lt_thrum_p0_VS_pin_p0_p85_sort.out

#149=14803/100

ref=/proj/uppstore2018025/nobackup/Lino/mashlz/ref/Lt_thrum_p0.fa
que=/proj/uppstore2018025/nobackup/Lino/mashlz/ref/Lt_pin_p0.fa
sbatch --array=1-149 -A snic2017-7-174 mashmap2.sh $ref $que Lt_thrum_p0_VS_pin_p0_p85_sort.out Lt_thrum_p0_VS_pin_p0_p85_nuc 100 /proj/uppstore2018025/nobackup/Lino/mashlz/Lt_thrum_p0_VS_pin_p0_p85_nuc/
sbatch --depend=afterok:2448088 -A snic2017-7-174 mashmap3.sh $ref /proj/uppstore2018025/nobackup/Lino/mashlz/Lt_thrum_p0_VS_pin_p0_p85_nuc/Lt_thrum_p0_VS_pin_p0_p85_nuc_ Lt_thrum_p0_VS_pin_p0_p85_sort.out 149 Lt_thrum_p0_VS_pin_p0_p85_nuc

```

## mashmap1.sh
**INPUT**  
ref_gen reference genome  
que_gen query genome  
out_name name of the directory with the output  
per_id Identity threshold for MashMap (recommended 85)  

**OUTPUT**  
out_name_sort.out table with coordinates of the MashMap alignment  

## mashmap2.sh
It call the R script **mashmap2.R**. Never lauch it from a interactive session.   
**INPUT**  
ref_gen reference genome  
que_gen query genome  
in_mash the output file of mashmap1.sh ( out_name_sort.out )  
out_name prefix output name  
n_rig number of lines to send for each SLURM_ARRAY_TASK_ID (recommended 100). You write number_of_lines_of_in_mash/n_rig in the slurm array (it cannot be bigger than 999)  
dir_out name of the directory with the output  

**OUTPUT**  
dir_out/out_name_SLURM_ARRAY_TASK_ID_tab.txt table with the coordinates of the nucmer alignment
dir_out/out_name_SLURM_ARRAY_TASK_ID.fa fasta file with the bp of que_gen. The gap "-" present in ref_gen has been removed, so the the coordinate are that one of ref_gen   
dir_out/out_name_SLURM_ARRAY_TASK_ID.maf maf file converted from the delta nucmer output  


## mashmap3.sh
It call the R script **mashmap3.R**  
**INPUT**  
in_ref reference genome    
in_pre dir_out/out_name from mashmap2.sh  
in_mash the output file of mashmap1.sh ( out_name_sort.out )  
nn numerb of SLURM_ARRAY_TASK_ID done in mashmap2.sh ( number_of_lines_of_in_mash/n_rig )  
out_name prefix output name  

**OUTPUT**  
out_name_bp.txt summary table for each ref_gen chromosome   
out_name.fa  fasta file of ref_gen with the bp of que_gen. All the gaps and the bp without alignment are coded like "n"  

# Correction of *L. trigynum* assembly  
The alignment between *L. tenue* and *L. trigynum* has been done with the [MashMap](https://github.com/marbl/MashMap)/[nucmer](http://mummer.sourceforge.net/manual/#nucmer) pipeline described above. The output is visualized with [RIdeogram](https://cran.r-project.org/web/packages/RIdeogram/vignettes/RIdeogram.html).  

![alt text](L_tenue_VS_L_trigy_50000_mbp7500_sel.png "Synteny plot")  
There is synteny between *L. tenue* and *L. tryginum*. In *L. tryginum* there are 9 big scaffold, according to the [karyotype](https://www.jstage.jst.go.jp/article/cytologia1929/48/4/48_4_833/_article/-char/ja/) should be 10 chromosomes. scaf_8 in *L. tryginum* is composed by fusion of LG6 and LG3 in *L. tenue*. scaf_9 (LG8) and scaf_7 (LG10) have a lot inversions in *L. tryginum* in comparision with *L. tenue*.  
The raw PacBio reads has been mapped against the *L. trigynum* genome. The region of HiC_scaffold_8 from *L. trigynum* (55460452-56135476) with the junction between LG3-LG6 of *L. tenue* contains 1992 PacBio reads. Merging these reads we obtain three regions, the first is homologous with the end LG3 and the third with the beginning of LG6 in *L. tenue*. While the second contains multiple hits among the *L. tenue* chromosomes. Eventually, we have cut the HiC_scaffold_8 in three with the **Edit_Ltri.R**:   

- HiC_scaffold_8:1-55663831 > scaf_8  
- HiC_scaffold_8:56071274-126084720 > scaf_10     
- HiC_scaffold_8:55663832-56071273 > scaf_15  

```
cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/L_tri

module load bioinfo-tools minimap2 samtools BEDTools


# Mapping of PacBio HiFi/CCS genomic reads on the L. trigynum genome

minimap2 -x asm20 L_trigy.fa /proj/uppstore2019057/private/Linum/raw/PacBio/linum_trigynum/pt_031/hifidata/pt_031_001/m64077_200820_162314.Q20.fastq > tri_hifi1.paf &
minimap2 -x asm20 L_trigy.fa /proj/uppstore2019057/private/Linum/raw/PacBio/linum_trigynum/pt_031/hifidata/pt_031_001/m64077_201023_120820.Q20.fastq > tri_hifi2.paf &

#select PacBio reads mapping at least 90% of their length to HiC_scaffold_8
awk '{if($6=="HiC_scaffold_8" && ($11/$2 >= 0.9) && $12 >= 15 ){print $6"\t"$8"\t"$9"\t"$1"\t"$11"\t"$2"\t"$12}}' tri_hifi1.paf > pro.BED
awk '{if($6=="HiC_scaffold_8" && ($11/$2 >= 0.9) && $12 >= 15 ){print $6"\t"$8"\t"$9"\t"$1"\t"$11"\t"$2"\t"$12}}' tri_hifi2.paf >> pro.BED

#region of interest (junction between LG3-LG6)
LG3 3968753 3973829 +   HiC_scaffold_8 55455414 55460452 +
LG6 13213994 13230282 + HiC_scaffold_8 56119331 56135476 +


# Merging of reads
echo -e "HiC_scaffold_8\t55460452\t56135476" > cut_nuc.BED
bedtools intersect -a pro.BED -b cut_nuc.BED -wa | bedtools sort -i stdin > int_hifi1_nuc.BED
bedtools merge -i int_hifi1_nuc.BED

HiC_scaffold_8	55444576	55663831
HiC_scaffold_8	55664574	56064342
HiC_scaffold_8	56071274	56155572

```

# Polishing and Detection of Repeat in *L. tryginum*  
In this script (**Ltri_polish_repeat.sh**) is outlined the polishing with [Pilon](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0112963) and the detection of Repeat in the Genome with [RepeatMasker/RepeatModeler](https://www.repeatmasker.org/). It calls the following scripts **map_X_pilon.sh**, **map_X_pilon2.sh**, **rep_Jua.sh**.  

# Second editing of *L. tryginum*

Based on the genes content the scaffold_9_pilon_pilon is misassembled, so we fix it. Furthermore, we rename and reverse the scaffold according to the alignement with *L. tenue*. We use the R script **Edit_Ltri2.R**.


```
cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/L_tri
module load bioinfo-tools samtools minimap2 BEDTools seqtk/1.2-r101

samtools faidx /crex/proj/uppstore2019057/private/Linum_ref/L_trigynum_pilon2.fasta scaf_9_pilon_pilon > Ltri_scaf9.fa
samtools faidx /crex/proj/uppstore2019057/private/Linum/Lt_thrum_v1/assembly/nuclear/REF_LA_me_pol_v1_noThrips.fa  LG8 > Lten_LG8.fa

minimap2 -x asm5 Ltri_scaf9.fa  Lten_LG8.fa > Ltri_scaf9_VS_Lten_LG8.paf

cut -f 1,3,4,5,6,8,9,10,11 Ltri_scaf9_VS_Lten_LG8.paf | sort -n -k 2 | awk '$8>=10000' > Ltri_scaf9_VS_Lten_LG8.txt

LG8     3       893042  -       scaf_9_pilon_pilon      21980775        22968678        257174  1251069
LG8     893149  1422631 +       scaf_9_pilon_pilon      22915876        23395846        175490  634223
```

I checked the presence of the chloroplaste and the mitochondrial genomes in the *L. trygium* assemblies mapping the chloroplaste and the mitochondrial genomes of *L. tenue*. There are some significant hits in chr_6. I checked the coverage using one sample sequenced with Illumina data (Tri-11-16). The region 59900000-60400000 has higher coverage (>300) comparing to the rest of the chromosome (25). So I masked that region with Bedtools.   

```

cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/check_HiFi_assembly

chl="/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/Lt_chl_10X_8-34-3_get/embplant_pt.K105.complete.graph1.1.path_sequence.fasta"

mito="/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/Lt_mit_10X_25M_8-34-3_get/embplant_mt.K127.scaffolds.graph1.1.path_sequence.fasta"

minimap2 -x asm5 /proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta $chl  > "Ltrigy_chl.paf" 
minimap2 -x asm5 /proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta $mito  > "Ltrigy_mito.paf" 

0.170505	chr_6	60059774	60085936	Chl	127286	153428	25948	26162	0.99182
0.44691	chr_6	59934412	59994885	Chl	85062	153428	58298	68573	0.85016
0.854554	chr_6	59934412	60057400	Chl	31258	151772	89789	131121	0.68478

##checking the coverage
ref=/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta
R1=/proj/uppstore2019057/private/Linum/raw/WGS/UC-2914/210521_A00605_0220_BH3C25DSX2/Sample_UC-2914-Tri-11-16/UC-2914-Tri-11-16_S254_L004_R1_001.fastq.gz
R2=/proj/uppstore2019057/private/Linum/raw/WGS/UC-2914/210521_A00605_0220_BH3C25DSX2/Sample_UC-2914-Tri-11-16/UC-2914-Tri-11-16_S254_L004_R2_001.fastq.gz
sbatch -A snic2022-22-695 fastp_bwa.sh  $R1 $R2 $ref Ltri_11-16 /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/check_HiFi_assembly/

module load bioinfo-tools samtools BEDTools
cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/check_HiFi_assembly
bedtools genomecov -ibam Ltri_11-16.bam -bg > Ltri_11-16.bed

        start      end mean median   sd
[1,] 59800000 59899999   23     23    6
[2,] 59900000 59999999 9342  10623 3163
[3,] 60000000 60099999 8967  10364 3124
[4,] 60100000 60199999  935    940  266
[5,] 60200000 60299999  919    955  260
[6,] 60300000 60399999  880    906  381
[7,] 60400000 60499999   28     23   43

#########Masking the regions
module load bioinfo-tools BEDTools

cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/check_HiFi_assembly
echo -e "chr_6\t"59900000"\t"60400000 > rem_Ltri.bed
ref=/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta
bedtools maskfasta -fi $ref -bed rem_Ltri.bed -mc n -fo REF_tmp.fa
mv REF_tmp.fa $ref

```


# Redo the Detection of Repeat

Detection of Repeat in the Genome with [RepeatMasker/RepeatModeler](https://www.repeatmasker.org/). It calls the following scripts **rep_Jua.sh**.  

```
cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/L_tri/repet2

ln -s /crex/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta

sbatch /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/L_tri/L_trigynum_pilon2/rep_Jua.sh L_trigynum_v1.fasta

sbatch -A snic2022-22-695 -J "rep_RMo" -p core -n 10 -t 58:00:00 --wrap="module load bioinfo-tools RepeatMasker; mkdir L_trigynum_v1_RMo; RepeatMasker -s -pa 10 -gff -lib RM_4031.FriFeb31412582023/consensi.fa.classified -dir L_trigynum_v1_RMo L_trigynum_v1.fasta"

cp L_trigynum_v1_RMo/L_trigynum_v1.fasta.out.gff /crex/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1_rep_Rmo.gff

```


# Annotation with [Braker](https://github.com/Gaius-Augustus/BRAKER) and [TSEBRA](https://github.com/Gaius-Augustus/TSEBRA)

The annotation pipeline combine the annotation predictions based on RNA-Seq data (BRAKER1) and a protein database (BRAKER2).  

The repetitive regions detected by [RepeatMasker/RepeatModeler](https://www.repeatmasker.org/) has been softmasked with [BEDTools](https://bedtools.readthedocs.io/en/latest/).  
```

cd /proj/uppstore2019057/nobackup/anno_braker2
module load bioinfo-tools BEDTools/2.29.2

awk '{print $1"\t"$4"\t"$5}' /crex/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1_rep_Rmo.gff > X_soft.BED

sed 's/a/A/g' /crex/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta | sed 's/t/T/g'  | sed 's/c/C/g'  | sed 's/g/G/g' | sed 's/Chr_/chr_/g' > pro.fa 

bedtools maskfasta -soft -fi pro.fa -bed X_soft.BED -fo L_trigynum_v1_soft_Rmo.fasta
```

RNA-Seq data from 4 different tissues (bud, stem, leaf and flower) has been mapped with [Star](https://github.com/alexdobin/STAR) using the script **Ltri_star_anno.sh**. The aligned reads has been used to run BRAKER1 with the UTR detection.    

```
sbatch -A snic2022-22-695 -J "Braker1_Rmo" -n 10 -t 155:00:00 --wrap='module load bioinfo-tools braker/2.1.6; cd $SNIC_TMP; export AUGUSTUS_CONFIG_PATH=/proj/uppstore2019057/nobackup/anno_braker2/augustus_config; braker.pl --genome /proj/uppstore2019057/nobackup/anno_braker2/L_trigynum_v1_soft_Rmo.fasta --bam /proj/uppstore2019057/nobackup/pro_next/Trinity/Ltri_6-30_Bud1Aligned.sortedByCoord.out.bam, /proj/uppstore2019057/nobackup/pro_next/Trinity/Ltri_6-30_Bud2Aligned.sortedByCoord.out.bam, /proj/uppstore2019057/nobackup/pro_next/Trinity/Ltri_6-30_Flo1Aligned.sortedByCoord.out.bam, /proj/uppstore2019057/nobackup/pro_next/Trinity/Ltri_6-30_Flo2Aligned.sortedByCoord.out.bam, /proj/uppstore2019057/nobackup/pro_next/Trinity/Ltri_6-30_Leaf1Aligned.sortedByCoord.out.bam, /proj/uppstore2019057/nobackup/pro_next/Trinity/Ltri_6-30_Leaf2Aligned.sortedByCoord.out.bam, /proj/uppstore2019057/nobackup/pro_next/Trinity/Ltri_6-30_Steam1Aligned.sortedByCoord.out.bam, /proj/uppstore2019057/nobackup/pro_next/Trinity/Ltri_6-30_Steam2Aligned.sortedByCoord.out.bam --softmasking --cores 10 --UTR=on --workingdir=Ltri_braker1_Rmo_UTR; mv Ltri_braker1_Rmo_UTR /proj/uppstore2019057/nobackup/anno_braker2/.'
```

I run BRAKER2 with the proteins of Malpighiales (*L. tenue*, *L. usitatissimum*, *M. esculenta*, *P. trichocarpa*, *S. purpurea*) download from [phytozome](https://phytozome-next.jgi.doe.gov/), for *L. tenue* we use just the longest trascript of each protein ([Gutiérrez-Valencia et al. 2022](https://www.sciencedirect.com/science/article/pii/S0960982222013641)) and  has been used to run BRAKER2.  

```
sbatch -A snic2022-22-695 -J "Braker2_Rmo" -n 10 -t 155:00:00 --wrap='module load bioinfo-tools braker/2.1.6; cd $SNIC_TMP; export AUGUSTUS_CONFIG_PATH=/proj/uppstore2019057/nobackup/anno_braker2/augustus_config; braker.pl --genome /proj/uppstore2019057/nobackup/anno_braker2/L_trigynum_v1_soft_Rmo.fasta --prot_seq=/proj/uppstore2019057/nobackup/anno_braker2/Lt_M_P_Lu_S.fa --softmasking --cores 10 --workingdir=Ltri_braker2_Rmo; mv Ltri_braker2_Rmo /proj/uppstore2019057/nobackup/anno_braker2/.'
```

The gene predictions (BRAKER1, BRAKER2) has been combined with [TSEBRA](https://github.com/Gaius-Augustus/TSEBRA).  

```
sbatch -A snic2022-22-695 --dependency=afterok:31655975 -J "ts_Rmo" -n 10 -t 155:00:00 --wrap='module load bioinfo-tools braker/2.1.6 TSEBRA/1.0.3-20211126-336c380; export AUGUSTUS_CONFIG_PATH=/proj/uppstore2019057/nobackup/anno_braker2/augustus_config; tsebra.py -g /proj/uppstore2019057/nobackup/anno_braker2/Ltri_braker1_Rmo_UTR/augustus.hints_utr.gtf,/proj/uppstore2019057/nobackup/anno_braker2/Ltri_braker2_Rmo/augustus.hints.gtf -c $TSEBRA_ROOT/config/default.cfg -e /proj/uppstore2019057/nobackup/anno_braker2/Ltri_braker1_Rmo_UTR/hintsfile.gff,/proj/uppstore2019057/nobackup/anno_braker2/Ltri_braker2_Rmo/hintsfile.gff -o Ltri_Rmo_UTR.gtf'
```

The coding DNA sequences (CDS) has been extracted with [AGAT](https://github.com/NBISweden/AGAT) and the annotation completeness of the genome was estimated by [BUSCO](https://busco.ezlab.org/).  

```
sbatch -A snic2022-22-695 --dependency=afterok:33761604 -J "AGAT" -n 5 -t 55:00:00 --wrap="cd /proj/uppstore2019057/nobackup/anno_braker2/BUSCO_ris; module load bioinfo-tools conda; export CONDA_ENVS_PATH=/proj/uppstore2019057/private/conda_env/; source conda_init.sh; conda activate agat_MF; agat_sp_extract_sequences.pl -g /proj/uppstore2019057/nobackup/anno_braker2/Ltri_Rmo_UTR.gtf -f /proj/uppstore2019057/nobackup/anno_braker2/L_trigynum_v1_soft_Rmo.fasta -t exon --merge -o Ltri_tsebra_Rmo_UTR.fa"

sbatch -A snic2022-22-695 --dependency=afterok:33830068 -J "BUSCO" -n 10 -t 155:00:00 --wrap="module load bioinfo-tools hmmer/3.2.1 metaeuk BUSCO/5.0.0; AUGUSTUS_CONFIG_PATH=/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/BUSCO_vari/augustus_config; cd /proj/uppstore2019057/nobackup/anno_braker2/BUSCO_ris; run_BUSCO.py -f -m transcriptome -i Ltri_tsebra_Rmo_UTR.fa -o Ltri_t_tseRmo_UTR -l eudicots_odb10 -c 10 --config /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/BUSCO_vari/config_busco_meta.ini"
C:96.4%[S:62.0%,D:34.4%],F:0.6%,M:3.0%,n:2326
```

# Detection of plastid contamination in Assemblies

This pipeline requires samtools, BEDTools, minimap2, fastp, and awk. You need an assembly and some short reads (preferably same individual). 
  
First, the short reads are trimmed and mapped against the assembly. The duplicated reads are removed with picard. All using the script **fastp_bwa.sh** 
```

cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/check_HiFi_assembly
ref=/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta
R1=/proj/uppstore2019057/private/Linum/raw/WGS/UC-2914/210521_A00605_0220_BH3C25DSX2/Sample_UC-2914-Tri-11-16/UC-2914-Tri-11-16_S254_L004_R1_001.fastq.gz
R2=/proj/uppstore2019057/private/Linum/raw/WGS/UC-2914/210521_A00605_0220_BH3C25DSX2/Sample_UC-2914-Tri-11-16/UC-2914-Tri-11-16_S254_L004_R2_001.fastq.gz
sbatch -A snic2022-22-695 fastp_bwa.sh $R1 $R2 $ref Ltri_11-16 /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/check_HiFi_assembly/

```

Second, the coverage is calculated with BEDTools and merged in windows with the R script **get_cov_win.R**.   

```
module load bioinfo-tools samtools BEDTools R_packages

bedtools genomecov -ibam Ltri_11-16.bam -bga > Ltri_11-16.bed

Rscript get_cov_win.R Ltri_11-16.bed 10000 &
Rscript get_cov_win.R Ltri_11-16.bed 100000 &
```

Third, select the windows with high coverage (more that for time the median). In *L. strictum* I select that one with more that 100 X.  

```


awk '{if($5>=100 ) {printf $1":"$2"-"$3" "}}' Ltri_11-16_win10000.txt
awk '{if($5>=100 ) {print $0}}' Ltri_11-16_win100000.txt
awk '{if($4>=100 ) {print $0}}' Ltri_11-16_win100000.txt
```

Fourth, the region are extracted and mapped against the [NCBI plastid database](https://www.ncbi.nlm.nih.gov/genome/organelle/) download the plastid 2023/02/16.  

```
module load bioinfo-tools samtools BEDTools minimap2 bioawk

ref=/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta
out_file=Ltri_plast_ris.txt
regio=(chr_1:6960001-6970000 chr_1:9400001-9410000 chr_4:22290001-22300000 chr_4:45300001-45330000 chr_5:11260001-11280000 chr_5:35450001-35460000 chr_6:26230001-26880000 chr_6:31170001-31180000 chr_6:59960001-60370000 chr_7:6820001-6830000 chr_8:13450001-13460000 chr_9:36300001-36310000)

mito=/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/check_HiFi_assembly/mitochondrion.1.1.genomic.fna
plas1=/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/check_HiFi_assembly/plastid.1.1.genomic.fna
plas2=/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/check_HiFi_assembly/plastid.2.1.genomic.fna

rm $out_file
j=0
len=${#regio[*]}

while [ $j -lt $len ]; do
    
  echo ${regio[$j]}
  reg=${regio[$j]}
  samtools faidx $ref $reg > pro.fa
  bp_tot=$(blen pro.fa | cut -f 3) 
	echo "$reg Bp tot $bp_tot" >> $out_file
	bp_match=$(minimap2 -x asm20 $mito pro.fa | cut -f 1,3,4 | bedtools sort | bedtools merge | awk '{bla +=$3-$2} END {print bla}')
	percent=$(bc <<< "scale=2; $bp_match / $bp_tot")
	echo "mitochondrion $bp_match $percent" >> $out_file

	bp_match=$(minimap2 -x asm20 $plas1 pro.fa | cut -f 1,3,4 | bedtools sort | bedtools merge | awk '{bla +=$3-$2} END {print bla}')
	percent=$(bc <<< "scale=2; $bp_match / $bp_tot")
	echo "plastid.1 $bp_match $percent" >> $out_file  
	bp_match=$(minimap2 -x asm20 $plas2 pro.fa | cut -f 1,3,4 | bedtools sort | bedtools merge | awk '{bla +=$3-$2} END {print bla}')
	percent=$(bc <<< "scale=2; $bp_match / $bp_tot")
	echo "plastid.2 $bp_match $percent" >> $out_file

let j++
done

cat $out_file  

```

Fifth, The out_file give for each region:
- The name with the total base pairs  
- the percentage of the region with similarity to mitochondrion database  
- the percentage of the region with similarity to plastid.1 database  
- the percentage of the region with similarity to plastid.2 database  
I assume that a region with 20% of similarity should be discarded if it is big enough.    

```
chr_1:6960001-6970000 Bp tot 10000
mitochondrion 4567 .45
plastid.1 837 .08
plastid.2  
chr_1:9400001-9410000 Bp tot 10000
mitochondrion 3226 .32
plastid.1 1994 .19
plastid.2 2057 .20
chr_4:22290001-22300000 Bp tot 10000
mitochondrion 2584 .25
plastid.1 312 .03
plastid.2  
chr_4:45300001-45330000 Bp tot 30000
mitochondrion 8212 .27
plastid.1 2598 .08
plastid.2 2632 .08
chr_5:11260001-11280000 Bp tot 20000
mitochondrion 11146 .55
plastid.1 180 0
plastid.2 180 0
chr_5:35450001-35460000 Bp tot 10000
mitochondrion 4961 .49
plastid.1  
plastid.2 270 .02
chr_6:26230001-26880000 Bp tot 650000
mitochondrion 13386 .02
plastid.1 3294 0
plastid.2 4199 0
chr_6:31170001-31180000 Bp tot 10000
mitochondrion 5028 .50
plastid.1  
plastid.2  
chr_6:59960001-60370000 Bp tot 410000
mitochondrion 409088 .99
plastid.1 153776 .37
plastid.2 308404 .75
chr_7:6820001-6830000 Bp tot 10000
mitochondrion 4530 .45
plastid.1 1084 .10
plastid.2  
chr_8:13450001-13460000 Bp tot 10000
mitochondrion 2796 .27
plastid.1 76 0
plastid.2 129 .01
chr_9:36300001-36310000 Bp tot 10000
mitochondrion 3249 .32
plastid.1  
plastid.2 
```

Sixth, hard masking with nnn of the plastid regions.  

```
module load bioinfo-tools samtools BEDTools R_packages
cd /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/plast/check_HiFi_assembly

echo -e 'chr_6\t59960001\t60370000' > tmp_NN.BED

ref=/proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1.fasta
bedtools maskfasta -fi $ref -bed tmp_NN.BED -mc n -fo /proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1_maskplastid.fasta
```

run Busco on the geneome:  

```
cd /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/04_results/busco_gen/
sbatch -A naiss2023-5-68 -J "BUSCO" -n 10 -t 155:00:00 --wrap="module load bioinfo-tools hmmer/3.2.1 metaeuk BUSCO/5.0.0; AUGUSTUS_CONFIG_PATH=/proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/BUSCO_vari/augustus_config; cd /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/04_results/busco_gen; run_BUSCO.py -f -m geno -i /proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1_maskplastid.fasta -o Ltri_geno -l eudicots_odb10 -c 10 --config /proj/uppstore2019057/nobackup/Ltenue_genome/04_results/Lino_MF/BUSCO_vari/config_busco_meta.ini"
C:95.6%[S:66.2%,D:29.4%],F:1.2%,M:3.2%,n:2326
```

# Annotation corrections of the S-locus
The correction of the of S-loucs region of *L. trigynum* are done in the script **Annotation_corrections_Ltrigynum.sh**.  
The correction of the of S-loucs region of *L. tenue* are done in the script **Annotation_corrections_Ltenue.sh**.  

