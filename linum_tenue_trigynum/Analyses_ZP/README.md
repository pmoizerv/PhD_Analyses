# Annotation using NewAnnotateRef.py

<ins>Folder</ins>: `05_Analyses_zp/01-Data/01-All_to_Lten/Ltenue` & `Ltri`

### 1) Create the softlink for the data

```
ln -s /proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/Ltri_Rmo_UTR_longest_4g.gtf Ltri_Rmo_UTR_longest_4g.gtf
ln -s /proj/uppstore2019057/private/Ltrigynum_genome/02_ref_genome/L_trigynum_v1_maskplastid.fasta L_trigynum_v1_maskplastid.fasta
ln -s /proj/uppstore2019057/private/Linum/Lt_thrum_v1/assembly/nuclear/REF_LA_me_pol_v1_noThrips.fa Data/REF_LA_me_pol_v1_noThrips.fa
ln -s /proj/uppstore2019057/private/Linum/Lt_thrum_v1/NBIS_delivery_linum_tenue_17_06_21/gff/gene-build/rc3_functional_Stringtie_transdecoder_longest.gff Data/rc3_functional_Stringtie_transdecoder_longest.gff
```
!!! No introns in the gff files

### 2) Run the python script 

```
module load bioinfo-tools ; module load python/2.7.15 
python NewAnnotateRef.py ../Data/REF_LA_me_pol_v1_noThrips.fa ../Data/rc3_functional_Stringtie_transdecoder_longest.gff
```
!! newer version does not work with the python script - syntaxe pb

!! The script automatically exclude all annotations different from cds or UTR = exclude the S-locus genes 

### 3) Process the output of NewAnnotateRef_mod.py

Cf JGV readme

#### Single position
<ins>0 fold</ins>
```
awk '{if ($6 == 3) print $1 , $2 , $4}' rc3_longest_Lten_no_thrips.ann > rc3_longest_Lten_no_thrips.ann.0fold.pos
awk '{if ($6 == 3) print $1 , $2 , $4}' Ltri_Rmo_UTR_longest_4g.ann > Ltri_Rmo_UTR_longest_4g.ann.0fold.pos
```
<ins>4 fold</ins>
```
awk '{if ($6 == 4) print $1 , $2 , $4}' rc3_longest_Lten_no_thrips.ann > rc3_longest_Lten_no_thrips.ann.4fold.pos
awk '{if ($6 == 4) print $1 , $2 , $4}' Ltri_Rmo_UTR_longest_4g.ann > Ltri_Rmo_UTR_longest_4g.ann.4fold.pos
```

#### Bed file 
<ins>0 fold</ins>
```
awk '{if ($6 == 3) print $1 , $2 - 1 , $2 , $4}' rc3_longest_Lten_no_thrips.ann > rc3_longest_Lten_no_thrips.ann.0fold.bed
awk '{if ($6 == 3) print $1 , $2 - 1 , $2 , $4}' Ltri_Rmo_UTR_longest_4g.ann > Ltri_Rmo_UTR_longest_4g.ann.0fold.bed
```
<ins>4 fold</ins>
```
awk '{if ($6 == 4) print $1 , $2 - 1 , $2 , $4}' rc3_longest_Lten_no_thrips.ann > rc3_longest_Lten_no_thrips.ann.4fold.bed
awk '{if ($6 == 4) print $1 , $2 - 1 , $2 , $4}' Ltri_Rmo_UTR_longest_4g.ann > Ltri_Rmo_UTR_longest_4g.ann.4fold.bed
```

#### 4) Test annotations with other programs

##### a. polymorphorama (gene sequence)

Need MSA with several individuals in it\
<ins>File to test on polymorphorama</ins>: https://www.dropbox.com/work/Linum/ltenue_ltrigynum_popgeno/alignments_Aliview

==> Test it locally on the computer with Marco's sequences of S-locus genes 


##### b. DNAsp (gene sequence)
Took the sequence from MF mail - as for polymorphorama


##### c. Degenotate (python script) = need annot + asm 

Only run for *Ltenue* as the python script of degenotate seems to have difficulties parsing .gtf files

<ins>Folder to run the script</ins>: `degenotate/`

<ins>Folder with the results</ins>: `05_Analyses_zp/01-Data/01-All_to_Lten/Ltenue/Degenotate_annot`

<ins>Script</ins>: Degenotate
```
python degenotate.py -a [annotation file] -g [genome fasta file] -o [output directory]
```

1. Run degenotate script

After installation on uppmax (mail Doulgas Scofield for cloning it in my directory) = run the script Degenotate directly in the degenotate folder
```
cd degenotate/ 
sbatch Degenotate
```
2. Remove some ID

Remove the `'1_pilon_pilon'` ID from the gff file of *Ltenue* (see with MF)
```
grep -v '1_pilon_pilon' rc3_functional_Stringtie_transdecoder_longest.gff > rc3_functional_Stringtie_transdecoder_longest_no_pilon.gff 
```
3. Extract the 0 and 4 folded positions
```
awk '{if ($5 == 0) print $1 , $2 , $3 , $4, $5}' degeneracy-all-sites.bed > degenotate_Ltenue.0fold.bed
awk '{if ($5 == 0) print $1 , $3 , $4}' degeneracy-all-sites.bed > degenotate_Ltenue.0fold.pos
awk '{if ($5 == 4) print $1 , $2 , $3 , $4, $5}' degeneracy-all-sites.bed > degenotate_Ltenue.4fold.bed 
awk '{if ($5 == 4) print $1 , $3 , $4}' degeneracy-all-sites.bed > degenotate_Ltenue.4fold.pos
```
4. Compare annotation NewAnnot and Degenotate
```
cd Data/Ltenue/NewAnnotate
tar zxvf rc3_longest_Lten_no_thrips.ann.0fold.bed.tgz
tar zxvf rc3_longest_Lten_no_thrips.ann.4fold.bed.tgz
head rc3_longest_Lten_no_thrips.ann.0fold.bed > ../Degenotate/grep_0_NewAnnot
head rc3_longest_Lten_no_thrips.ann.4fold.bed > ../Degenotate/grep_4_NewAnnot
cd ../Degenotate
grep -f grep_0_NewAnnot degenotate_Ltenue.0fold.bed 
grep -f grep_4_NewAnnot degenotate_Ltenue.4fold.bed 
```
==> same positions annotated as 0 or 4 folded with both softwares

# piN/piS using PIXY

Cf README Jgv

<ins>Script</ins>: 
`r/proj/snic2020-2-27/nobackup/Ltenue_Ltrigynum_genome/03_scripts/scripts_jgv/linum_tenue_trigynum/07_polym_selection/run_pixy_pop_sites.sh`

<ins>Input</ins>: see information in script. VCF file has to be compressed (*gz) and indexed (*gz.tbi). 


### 1) Prep the gVCF to run pixy

gvcf from Pana
```
ln -s /proj/snic2020-2-27/nobackup/Ltenue_Ltrigynum_genome/04_results/analyses_jgv/03_variant_calling_filtering/summ_pm_0.1.dp_5_200.ab_0.4_0.6.0_all_LG/lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.vcf lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.vcf
```
Compress gvcf from Pana
```
ln -s /proj/snic2020-2-27/nobackup/Ltenue_Ltrigynum_genome/04_results/analyses_jgv/03_variant_calling_filtering/summ_pm_0.1.dp_5_200.ab_0.4_0.6.0_all_LG/lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.vcf.gz lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.vcf.gz
```
Compress indexed gvcf from Pana
```
ln -s /proj/snic2020-2-27/nobackup/Ltenue_Ltrigynum_genome/04_results/analyses_jgv/03_variant_calling_filtering/summ_pm_0.1.dp_5_200.ab_0.4_0.6.0_all_LG/lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.vcf.gz.tbi lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.vcf.gz.tbi
```
Remove the weird ind (`Ten-17-44_R1_001_merge`)+ compress + index the new vcf
```
sbatch ../04-Scripts/02-Selection/run_VCF_224ind
```
### 2) Get the list of genes 

#### a - *Ltenue*
```
cd 05_Analyses_zp/01-Data/01-All_to_Lten/Ltenue/
tar zxvf rc3_functional_Stringtie_transdecoder_longest_no_pilon.gff.tgz
awk '{if ($3 == "gene") print $0;}' rc3_functional_Stringtie_transdecoder_longest_no_pilon.gff | awk '{ print $1"\t"$4"\t"$5 }' > rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr_start_end.bed
mv rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr_start_end.bed ../02-Selection/01-Pixy
```
#### b - *Ltryginum*
```
cd 05_Analyses_zp/01-Data/01-All_to_Lten/Ltryg/
awk '{if ($3 == "gene") print $0;}' Ltri_Rmo_UTR_longest_4g.gtf | awk '{ print $1"\t"$4"\t"$5 }' > Ltri_Rmo_UTR_longest_4g_gene_chr_start_end.bed
mv Ltri_Rmo_UTR_longest_4g_gene_chr_start_end.bed ../02-Selection/01-Pixy
```

### 3) Get the list of inds 

<ins>File</ins>: `/proj/snic2020-2-27/nobackup/Ltenue_Ltrigynum_genome/04_results/analyses_jgv/03_variant_calling_filtering/lten_ltri_pops_sample_ID_226.txt`

<ins>Remove the weird ind from the list (cf Tanja & Pana)</ins>: `lten_ltri_pops_sample_ID_224.txt` (in `/proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/04_results/analyses_zp/02-Selection/Pixy`)

### 4) Get the gene's name 

#### a - *Ltenue*
```
cd 05_Analyses_zp/01-Data/01-All_to_Lten/Ltenue/
awk '{if ($3 == "gene") print $9;}' rc3_functional_Stringtie_transdecoder_longest_no_pilon.gff > rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_ann
cut -d ';' -f 1 rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_ann > rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_ann2
rm rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_ann
cut -d '=' -f 2 rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_ann2 > rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_ann
rm rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_ann2
mv rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_ann2 ../../02-Selection/01-Pixy
```
#### b - *Ltryginum*
```
cd 05_Analyses_zp/01-Data/01-All_to_Lten/Ltryg
awk '{if ($3 == "gene") print $9;}' Ltri_Rmo_UTR_longest_4g.gtf > Ltri_Rmo_UTR_longest_4g_gene_ann
cut -d '=' -f 2 Ltri_Rmo_UTR_longest_4g_gene_ann > Ltri_Rmo_UTR_longest_4g_gene_ann2
rm Ltri_Rmo_UTR_longest_4g_gene_ann ; mv Ltri_Rmo_UTR_longest_4g_gene_ann2 Ltri_Rmo_UTR_longest_4g_gene_ann
mv Ltri_Rmo_UTR_longest_4g_gene_ann ../../02-Selection/01-Pixy
```
### 5) Soft link for the 0 and 4 fold pos files

!! 1st remove the last coloumn of the .pos files
```
cut -d " " -f 1,2 {file_name}.pos > {file_name}.no_gene_name.pos
```

#### a - *Ltenue*
<ins>Degenotate</ins>
```
ln -s /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/01-All_to_Lten/Ltenue/Degenotate_annot/degenotate_Ltenue.0fold.pos degenotate_Ltenue.0fold.pos
ln -s /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/01-All_to_Lten/Ltenue/Degenotate_annot/degenotate_Ltenue.4fold.pos degenotate_Ltenue.4fold.pos
```
<ins>NewAnnot</ins>
```
ln -s /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/01-All_to_Lten/Ltenue/NewAnnotate_annot/rc3_longest_Lten_no_thrips.ann.0fold.pos rc3_longest_Lten_no_thrips.ann.0fold.pos
ln -s /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/01-All_to_Lten/Ltenue/NewAnnotate_annot/rc3_longest_Lten_no_thrips.ann.4fold.pos rc3_longest_Lten_no_thrips.ann.4fold.pos
```
#### b - *Ltryginum*
```
ln -s /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/01-All_to_Lten/Ltryg/Ltri_Rmo_UTR_longest_4g.ann.0fold.pos Ltri_Rmo_UTR_longest_4g.ann.0fold.pos
ln -s /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/01-All_to_Lten/Ltryg/Ltri_Rmo_UTR_longest_4g.ann.4fold.pos Ltri_Rmo_UTR_longest_4g.ann.4fold.pos
```

### 6) Run pixy with NewAnnotate 0/4 positions

- [ ] $1 - gvcf
- [ ] $2 - pi
- [ ] $3 - pop file 
- [ ] $4 - bed file 
- [ ] $6 - position file
- [ ] $7 - 0fold

```
sbatch -A naiss2023-5-68 run_pixy_pop_sites.sh lten_pops.LG_all.124.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_lten.masked_high_cov_1.5x_50_AB_0.15_0.85.vcf.gz pi lten_pops_sample_ID_123.txt rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr_start_end.bed rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr rc3_longest_Lten_no_thrips.ann.0fold.no_gene_name.pos 0fold

sbatch -A naiss2023-5-68 run_pixy_pop_sites.sh ltri_pops.100.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_ltri.masked_high_cov_1.5x_50_AB_0.15_0.85.vcf.gz pi ltri_pops_sample_ID_100.txt Ltri_Rmo_UTR_longest_4g_gene_chr_start_end.bed Ltri_Rmo_UTR_longest_4g_gene_chr Ltri_Rmo_UTR_longest_4g.ann.0fold.no_gene_name.pos 0fold
``` 

### 7) Problem when looking at plot

--> *4fold sites considered while too few informative sites?* (which might bias the pi estimates)

```
awk '{if ($6 <= 30) print $1 , $2 , $3 , $4 , $5 , $6 , $7 , $8 , $9}' lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.224ind.recode.rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr.0fold_pi.txt | grep -v 'NA' | grep 'lten' | wc -l
```
15231 for both species

```
awk '{if ($6 <= 30) print $1 , $2 , $3 , $4 , $5 , $6 , $7 , $8 , $9}' lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.224ind.recode.rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr.4fold_pi.txt | grep -v 'NA' | grep 'ltri' | wc -l
```
57639 for both species 

>> --> Subselect the pixy output 4 fold files with filter for 'no_sites' (=< 50 / 100 / 200) + filter out the exact same lines in the 0 fold sites

#### a - Rename

Rename the `chromosome window_pos_1 window_pos_2 columns` like this : `chromosome_window_pos_1_window_pos_2` for 0/4 fold files = will be the position's name

<ins>4 fold</ins>
```
awk 'BEGIN{OFS="_"} {print $2,$3,$4}' lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.224ind.recode.rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr.0fold_pi.txt > pos_names_0fold
```
<ins>0 fold</ins>
```
awk 'BEGIN{OFS="_"} {print $2,$3,$4}' lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.224ind.recode.rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr.4fold_pi.txt > pos_names_4fold
```
#### b - Add name

Add the position's name to the pixy output file + keep the original file for now

<ins>4 fold</ins>
```
paste lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.224ind.recode.rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr.4fold_pi.txt Pixy_all_4fold_pos_names > Pixy_all_4fold.txt
```
<ins>0 fold</ins>
```
paste lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.224ind.recode.rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr.0fold_pi.txt Pixy_all_0fold_pos_names > Pixy_all_0fold.txt
```
#### c - Extract

Extract the lines for which no_sites >= 50 / 100 / 200

<ins>Script</ins>: `run_filter_sites.sh`

### 8) Plot the results 

Locally on Rstudio using the script from Juanita - `Script_JGV_modif_pi.R`

--> Even with the filtering, piN/piS of *Lten* is on average higher than for Ltrig (even if diff is less imp after filtering)

--> Another filtering step is to remove the 4fold positions for which `pi = 0` -> if a lot of positions are concerned, then piN/piS estimate is bias as only for couple of gene

cf excel file `Nb_genes_Pixy` (less genes kept for Ltrig's pops)

>> ==> In the end, comparison of the means and medians separately for 0 and 4fold pi's estimations using Wilcoxon-test : 
>>- medians at pi=0 for both 0 and 4fold for Ltrig (even with no filter) 
>>- Bottlenecks ? Strong linked selection ? 

# Tajima'S D - vcftools

<ins>Folder</ins> : `Ltenue_Ltrigynum_genome/05_Analyses_zp/02-Selection/02-TajimaD`

<ins>Softlink</ins>: 
```
ln -s /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/02-Selection/01-Pixy/lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.224ind.recode.vcf.gz lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.224ind.recode.vcf.gz
ln -s /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/01-All_to_Lten/Ltenue/NewAnnotate_annot/rc3_longest_Lten_no_thrips.ann.0fold.bed rc3_longest_Lten_no_thrips.ann.0fold.bed
ln -s /proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/01-All_to_Lten/Ltenue/NewAnnotate_annot/rc3_longest_Lten_no_thrips.ann.4fold.bed rc3_longest_Lten_no_thrips.ann.4fold.bed
```

### 1) Run Tajima's D per pop

<ins>Script</ins>: `Tajima_per_pop.sh` + `Tajima_D.R` 

Ran with a wdw of 100 000 bp + for all pos / 0 fold / 4 fold ones 

### 2) Results 

<ins>Folder</ins>: `/100000/{specie}/`

<ins>Summary</ins>: 
- [ ] Tajima's D is higher for Ltri pops, when considering all positions 
- [ ] Tajima's D mean < 0 for Lten = recent selective sweep ? population's expansion ? bottleneck ? 
- [ ] Tajima's D mean > 0 for Ltri = balancing selection / reduced pop size 
- [ ] Signif different means & medians (Wilcoxon's test) but no signif differences between populations (Dunn's test)

# Re-analses with VCF based on new mapping

*L. trigynum* reads mapped to *L. trigynum* assembly\
*L. tenue* reads mapped to *L. tenue* assembly 

<ins>Folder</ins>:
- `05_Analyses_zp/01-Data/02-New_vcf/02-Ltrig_to_Ltrig/`
- `05_Analyses_zp/01-Data/02-New_vcf/02-Lten_to_Lten/`

Previous steps done by Juanita - see with her where are the files etc 

<ins>Filtering step done by ZP</ins>: allele balance (AB)

### 1) Allele Balance Filter

<ins>Folder</ins>:

A - `/Ltrig_to_Ltrig/`
>>`Test_TS_script/`# Allele balance test with TS script in java - did not worked
>>
>>`Repeat_Masking_Lusi/`# Allele balance with MF script, based on Ltrig vcf with repeats masked using Lusi library 
>>
>>`Repeat_Masking_Ltrig/`# Allele balance with MF script, based on Ltrig vcf with repeats masked using Ltrig library 
>>>`{values_AB}/`# Res of AB scripts - the new vcf + Fis per pop after fitlering
>>>
>>>`Fis_before_filtering/`# Fis per pop before filtering

B - `/Lten_to_Lten/`
>>`{values_AB}/` # Res of AB scripts + Fis per pop after fitlering
>>`Fis_before_filtering/` # Fis per pop before filtering 

<ins>Scripts</ins>: `filter_DP_DP4_x_bcftools.sh`\
Need the following awk dependencies in the same folder as the script : `filter_AD_inv.awk` + `filter_DP4_bcf_inv.awk` + `filter_DP_miss_inv.awk`

<ins>Output</ins>: 
- `ltri_pops.100.biallelic_snp.inv.filter_no_sib_01.masked_reps_lusi.masked_high_cov_1.5x_50_AB_{values_AB}.vcf`
- `lten_pops.LG_all.124.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_lten.masked_high_cov_1.5x_50_AB_{values_AB}.vcf`

### 2) Fis estimation per pop, before and after filtering 

<ins>Folder</ins>: `05_Analyses_zp/01-Data/02-New_vcf/{specie}/{value_AB}/Fis_per_pop/`

<ins>Scripts</ins>: `Het_per_pop.sh`  + `Fis_figures.R`

<ins>Output</ins>: `{pop_nb}_aft.het` + `{pop_nb}_bef.het`

<ins>Plot</ins>: `Plot_Fis_pops_A_B_all_filters.pdf`

<ins>Results</ins>: 
- [ ] In brief, *Fis* higher after allele balance filtering for all pops of Ltri
- [ ] Different filtering values tested and the "best" one (with high Fis per pop for Ltri and low for Lten, as expected) = 0.15/0.85

>>> => **Run Pixy with the Lten & Ltri vcf after these filtering values** 

### 3) Pixy on the new vcf

<ins>Folder</ins>: `05_Analyses_zp/02-Selection/01-Pixy/Lten_to_Lten/ OR  /Ltri_to_Ltri/`

<ins>Scripts</ins>: 
- `run_VCF_filter_ind`

1 ind missing from ltri vcf file : `TRI-1-33-2_R1_001_merge` - OK seen with JGV\
--> remove it from the list of pop$ call the new pop file with suffix `_100`\
--> remove it from the list of its pops (`Ltri_pop_01`)

- run_pixy_pop_sites.sh

run pixy on both vcf - on 4 and 0 fold positions 


- Pixy_sep_vcf.R

run plot's script 

<ins>Results</ins>:

`02-Selection/01-Pixy/Lten_to_Lten`
```
lten_pops.LG_all.124.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_lten.masked_high_cov_1.5x_50_AB_0.15_0.85.rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr.0fold_pi.txt
lten_pops.LG_all.124.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_lten.masked_high_cov_1.5x_50_AB_0.15_0.85.rc3_functional_Stringtie_transdecoder_longest_no_pilon_gene_chr.4fold_pi.txt
```
`02-Selection/01-Pixy/Ltri_to_Ltri`
```
ltri_pops.100.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_ltri.masked_high_cov_1.5x_50_AB_0.15_0.85.Ltri_Rmo_UTR_longest_4g_gene_chr.0fold_pi.txt
ltri_pops.100.biallelic_snp.inv.filter_no_sib_01.masked_masked_reps_ltri.masked_high_cov_1.5x_50_AB_0.15_0.85.Ltri_Rmo_UTR_longest_4g_gene_chr.4fold_pi.txt
```
<ins>Plots & stats tests</ins>:
- `pin2pis_comp_within_sp_pop` - constructed keeping the genes for which estimations for all individuals in all populations in each species 
- `pin2pis_dunn_test_comp_within_sp_pop_all_ajd.xlsx`

Briefly, consistent with theory, piN/piS significantly higher for *Ltrig* pops compared to *Lten* 

### 4) Tajima's D

Estimated per populations, for both species using the sep vcf, for windows of 100 kbp, on all sites / 0fold and 4fold ones

<ins>Folder</ins>: `02-Selection/02-TajimaD/{species}/{sites}`

<ins>Script</ins>:
- `Tajima_per_pop.sh` : Estimate tajima's D using vcf tools
- `filter_vcf_0_4_fold_positions.sh` : Filter out the 0 and 4 fold positions from the vcf - but took too many times for 0fold positions so finally used the files from Panag (see with him how he filtered the vcf, he has an efficient way of doing it)
- `TajimaD_Sep_vcf.R` + `TajimaD_Sep_vcf_04fold.R` : Make the plots of the Tajima's D estimates - just filtered out the NA

<ins>Results</ins>: 
-     `Folder/{pop}.{site}.TajimaD.Tajima.D`
-     `Plot_TD.pdf` + `TD_dunn_test_mean.txt`

==> Briefly, no significant differences between mean Tajima's D of *Ltri* pops and *Lten* ones (Kruskal-Wallis chi-squared = 15, df = 15, p-value = 0.4514).\ 
==> But global mean wilcoxon test significant (W = 9, p-value = 0.01813)\
Though variance greater in *Ltrig*

### 5) Windowed pi

Estimated on windows of 100 kpb using vcftools - as JGV did in her paper 

<ins>Folder</ins>: `02-Selection/03-Pi/{species}`

<ins>Script</ins>: `Pi.sh` + `Pi.R`

<ins>Results</ins>: 
- `{specie}_{pop}.Pi.windowed.pi`
- Plot = `Plot_Pi.pdf`
- Stats = Kruskal-Wallis, NS

Briefly, higher Pi for Ltrig pop but differences are not significant (Kruskal-Wallis chi-squared = 15, df = 15, p-value = 0.4514)\
Wilcoxon test on global mean = signif diff betw species (W = 64, p-value = 0.0009391)

# DoS using *L. maritimum* as an outgroup for both species

<ins>Folder</ins>: `/04-DoS_Lmaritimum/`

Cf `README` in this folder

# Haplotype network for *LtWRD44* & *LtTSS1* with both species reads

<ins>Folder</ins>: `/03-Haplotype_network/`

Cf `README` in this folder
