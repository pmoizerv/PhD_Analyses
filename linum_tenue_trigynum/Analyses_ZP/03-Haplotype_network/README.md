# HAPLOTYPE NETWORK RECONSTRUCTION

<ins>Aim</ins>: Have gene's aln with short reads for all inds of Ltri and Lten for both WRD44 and TSS1


<ins>Folder</ins>: 
- `05_Analyses_zp/03-Haplotype_network/$specie/` = files per species + MSA per species
- `05_Analyses_zp/03-Haplotype_network/MSA_both_species/` = MSA per genes with both Lten & Ltri short reads data + MF sequences 
- `05_Analyses_zp/03-Haplotype_network/TSS1_WRD44_Lten_Ltri_Mf/` = work Marco
- `05_Analyses_zp/Scripts/03-Haplotype_network` = scripts used for the analyses

<ins>Files needed</ins>: 
- [ ] S locus genes for both Lten and Ltri - first TSS1 and WRD44
https://www.dropbox.com/work/Linum/ltenue_ltrigynum_popgeno/alignments_Aliview
- [ ] **Annotations of TSS1 and WRD44** 

Lten
```
/proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/01-Annotations/Ltenue/rc3_functional_Stringtie_transdecoder_longest_no_pilon.gff.tgz
```
Ltri
```
/proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/05_Analyses_zp/01-Data/01-Annotations/Ltrig/Ltri_Rmo_UTR_longest_4g.gtf
Ltri_Lten_Slocus_10_genes_TS.xlsx for the genes names 
``` 
- [ ] **Short reads** (cf mail Juanita)

Ltri
```
/proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/04_results/analyses_jgv/02_mapping/ref_ltri_v1/
```
Lten
```
/proj/uppstore2019057/nobackup/Ltenue_Ltrigynum_genome/04_results/analyses_jgv/02_mapping
```

<ins>Scripts</ins>:
- `bam2cons.sh` + `Fasta_per_gene.py` = generate 1 sequence per individuals and then 1 sequence per gene (separately for each species)
- `Aln_per_spe.sh` = Keep only the ind in the list of populations + aln the MSA per gene using muscle and T-COFFEE
- `HaploNet_analyse.R` = R script for the haplotype netwrok analyse

!!! <ins>**WARNINGS**</ins>: 
- For TSS1 - Ltri = also cds
- For TSS1, take the reverse complement sequence for both Lten and Ltri (when comparison to the already existing aln of Mf)
- remove the "pin" individuals from Ltenue
- remove additional ind for Ltenue (because to small coverage (<'2') so only "NNNNNN" (n=17))
- Only work with the 1st 2 exon of WRD44 (aln not ok + too many missing seq from the short reads for the other exons)

> CF `Inds_Lten_Ltri.xlsx` for details about the ind + pop per species

## Steps

1 - From the gff, extract the 2 genes from the pop reads & create 1 fasta file per gene containing sequences for all individuals of 1 species
>`bam2cons.sh` + `Fasta_per_gene.py`

2 - Aligned all sequences + remove the individuals with only "NNN" + check quality of the alignments
> `Aln_per_spe.sh`

3 - Run the haplotype network analyses on R + make the figure 
> `HaploNet_analyse.R`

## Additional command lines
Used to get 1 MSA per gene containing the sequences of MF + the short reads sequences

##### Rename the sequences with seqkit
```
seqkit replace -p "(.+)" -r '{kv}' -k Names_species_pops TSS1.fasta > TSS1_names_spe_pops.fasta
```
##### Overview the FASTA headers containing "Lten" :
```
seqkit grep --by-name --use-regexp --ignore-case --pattern Lten test.fas | seqkit head -n 3 | seqkit seq --name
```
##### Aln with prank :
```
prank -d=WRD44_gene_Lten_less_ind.fasta -o=WRD44_gene_Lten_less_ind_PRANK.fasta
```
##### Grep the same ind in TSS1 and WRD44 for Ltenue
```
seqkit grep -f Inds_comm_TSS1 WRD44_gene_Lten.fasta -o WRD44_gene_Lten_comm_ind_TSS1.fasta
```
##### Keep only the 1st exon of WRD44
i.e. remove the rest of the sequence after pos 1692
```
seqkit mutate -d 1693:-1 WRD44_gene_Lten_inds_comm_exons1.fasta -o WRD44_gene_Lten_inds_comm_exons1_test.fasta
```

## Results

For both, see results in `05_Analyses_zp/03-Haplotype_network/TSS1_WRD44_Lten_Ltri_Mf/{gene}`

Figure `Haplotype_network.png`

For both genes, path from *L. tenue* to *L. trigynum* = 1 step = only once
