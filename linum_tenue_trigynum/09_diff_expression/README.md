## Transcriptomics

This folder contains scripts used to conduct transcriptome-based analyses. 

**Content:**

1. **get_genome_index.sh:** generates genome indices using STAR. See arguments description in the script. Usage: <br />

```
sbatch get_genome_index.sh No_cores genome_index_dir reference_genome.fa reference_genome.CDS_exon.gtf read_length

```

**Input:**      - reference_genome.fa: reference genome in fasta format. <br />
                - reference_genome.CDS_exon.gtf: annotation containing CDS and exons in .gtf format.  <br />

**Output:**     - genome_index_dir: directory containing genome index. <br />

2. **map_rnaseq_STAR.sh:** maps RNA reads to the reference genome using the annotation and counts the number of uniquely mapped reads to each feature. Usage to only keep read mapping to no more than once locus:

```
sbatch map_rnaseq_STAR.sh No_cores path/to/genome_index_dir/ sample_ID_tissue_R1_001.fastq.gz sample_ID_tissue_R2_001.fastq.gz annotation_ID 1
```

**Input:**  - path/to/genome_index_dir/: genome index directory previously obtained with `get_genome_index.sh`. <br />
            - sample_ID_tissue_R1_001.fastq.gz: forward RNA reads. <br />
            - sample_ID_tissue_R2_001.fastq.gz: reverse RNA reads. <br />

**Output:** - sample_ID_tissue_annotation_ID.Aligned.sortedByCoord.out.bam: RNA reads mapped to the reference genome. <br />
            - sample_ID_tissue_annotation_ID.ReadsPerGene.out.tab: counts of RNA reads mapped to features in the annotation. <br />


3. **diff_expression_analyses_morph.R:** process *ReadsPerGene.out.tab files to obtain count per feature, run DESeq analyses and produce Vulcano plots. Usage, e.g.:

```
Rscript diff_expression_analyses_morph.R string_ReadsPerGene.out.tab tissue string_to_remove_name_file output_prefix genes_to_highlight sample_ID_morph
```
