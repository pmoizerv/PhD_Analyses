# 11/03/2022
# Author: Juanita Gutierrez-Valencia

# Tutorials used to perform these analyses:
# Analyzing RNA-seq data with DESeq2: http://bioconductor.org/packages/devel/bioc/vignettes/DESeq2/inst/doc/DESeq2.html#plot-counts
# https://hbctraining.github.io/DGE_workshop_salmon_online/schedule/links-to-lessons.html



# This script is used to:

# 1- Process *ReadsPerGene.out.tab to obtain count per feature.
# 2- Produce matrix to input into DESeq2.
# 3- Run DESeq analyses.
# 4- Produce present Vulcano plots. 

# The aim is to conduct these analyses per tissue using morph as treatment. 

require("data.table")
require("DESeq2")
require("EnhancedVolcano")
require("tidyverse")
require("apeglm")
require("ggplot2")
require("ggsignif")
require("ggpubr")

args=commandArgs(TRUE)
options(warn=-1, warning.length=2000, scipen = 999)
wd=getwd()
cat(paste("cd", wd, "\n"), fill=T)

args[[1]] <-"ReadsPerGene.out.tab" # String matching files to analyze.
args[[2]] <- "pistil" # tissue in analyses.
args[[3]] <- ".adapt.qc.trimm.fastq.gz_rc3_functional_indel_manual_no_g133_mapNmax_01.ReadsPerGene.out.tab" # string to be removed from sample naming in df.
args[[4]] <- "P22401_TEN_pistil_rc3_functional_indel_manual_no_g133_mapNmax_01" # Prefix used to save output from these analyses.
args[[5]] <- "gene_ID_short_annotation_slocus_ltenue.txt" # File listing genes to be checked for using the names as they appear in the annotation used to map the reads.
args[[6]] <- "P22401_rna_seq_sampleID_tissue_morph_mod.txt" # File listing sample ID and their morph.

file_name_string=args[[1]]
tissue=args[[2]]
remove_string_sampleID=args[[3]]
out_name=args[[4]]
results_gene=args[[5]]
sample_morph=args[[6]]

# List all files matching file name string (this is, name root common to *pi.txt, *dxy.txt and *fst.txt files)
file_name_string_ls = sort(list.files(pattern = file_name_string))
file_name_string_ls

# Subset to only keep runs coming from the same tissues
file_tissue = grep(tissue, file_name_string_ls, value = T)

# Create rawCounts df
file_tissue_ls = lapply(file_tissue, function(x)
  fread(
    x,
    col.names = c(
      "gene_ID",
      "unstranded_counts",
      "1st_read_strand_counts",
      "2nd_read_strand_counts"
    )
  ))

file_tissue_ls = setNames(file_tissue_ls, file_tissue)

mod_df = function(x) {
  # Exclude rows that do not represent genes
  no_genes = grep("N_", x$gene_ID, value = T)
  genes = subset(x,!(gene_ID %in% no_genes))
  # Only take unstranded_counts
  genes = genes %>% select(gene_ID, unstranded_counts)
  return(genes)
}

# Apply function to each df with gene counts
file_tissue_ls = lapply(file_tissue_ls, function(x) mod_df(x))

# Rename columns using file names
NGI_ID = substr(file_tissue, 1, 10)

# Function to rename column
mod_col = function(x, new_col="P22401_103") {
  # Rename column "unstranded_counts" using the shortened version of the file name
  colnames(x)[2]=c(new_col)
  return(x)
}

# Apply it to each df in the list and name in the vector using the function mod_col
gene_ID_sample_counts_ls = map2(file_tissue_ls, NGI_ID, mod_col)

# Merge into a single df by using "gene_ID" as 
gene_ID_sample_counts_df = gene_ID_sample_counts_ls %>% reduce(left_join, by = "gene_ID")

# Convert "gene_ID" into row names
gene_ID_sample_counts_df = gene_ID_sample_counts_df %>% remove_rownames %>% column_to_rownames(var="gene_ID")

# Rename raw counts df for handling purposes
rawCounts = gene_ID_sample_counts_df

# Read file with sample ID and condition (=morph) information
sample_df = read.table(sample_morph, header = T)

# Create field that will match 
sample_df$ind_ID = substr(sample_df$mod_User_ID, 1, 9)

# Add "morph" information and subset to keep the tissue of interest
sample_df = sample_df %>%
  mutate(morph = case_when(grepl("pin",  mod_User_ID) ~ "pin",
                           grepl("thrum",  mod_User_ID, ignore.case = TRUE) ~ "thrum"))

# Keep only samples that are in the rawCounts
samples2keep = names(rawCounts)

# Subset to only keep the relevant samples
sample_df = subset(sample_df, NGI_ID %in% samples2keep)

# Keep only the relevant columns and add "new_run_ID" as row names
sample_df = sample_df %>% remove_rownames %>% column_to_rownames(var = "NGI_ID") %>% select(morph, ind_ID)

sampleData = sample_df

# Special step to be modified: remove duplicated sample (this is, individual)
sampleData = sampleData %>% distinct()

# Put the columns of the count data in the same order as rows names of the sample mapping, then make sure it worked
rawCounts = rawCounts[,unique(rownames(sampleData))]
all(colnames(rawCounts) == rownames(sampleData))

# Construct the DESeqDataSet object from the matrix of counts and the sample information table
deseq2data = DESeqDataSetFromMatrix(countData=rawCounts, colData=sampleData, design= ~ morph)

# Run the actual differential expression analysis
dds = DESeq(deseq2data)

# The null hypothesis is that there is no differential expression across the two sample groups (LFC == 0).
# DESeq2, the Wald test is the default used for hypothesis testing when comparing two groups (https://hbctraining.github.io/DGE_workshop_salmon_online/lessons/05a_hypothesis_testing.html)

# Each gene that has been tested will be associated with a p-value. It is this result which we use to determine which genes are considered significantly differentially expressed. 
# We cannot use the p-value directly. Since each p-value is the result of a single test (single gene). The more genes we test, the more we inflate the false positive rate. This is the multiple testing problem.
# Syntax:
# contrast <- c("condition", "level_to_compare", "base_level")
# results(dds, contrast = contrast)

# Obtain Wald tests: results

contrast = c("morph", "thrum", "pin")

res = results(dds, contrast = contrast, alpha = 0.05)

# Add gene identifier for gene_ID in DE df to save
gene_ID = row.names(res)

res_mod = res %>% as_data_frame()
res_mod$gene_ID = gene_ID

write.table(res_mod, file=paste(out_name, "_DESeq_results_pre-shrink.txt", sep=""), col.names=T, row.names=F, quote=F, sep="\t")

# Preliminary glance at genes annotated in the S-locus based on genes specified in file results_gene
Res = res %>% 
  data.frame() 

Res$gene=rownames(Res)

slocus = read.table(results_gene, header=T)

Res_slocus = subset(Res, gene %in% slocus$gene_ID_annotation)

# Save this slocus-specific results
write.table(Res_slocus, file=paste(out_name, "_DESeq_results_slocus_pre-shrink.txt", sep=""), col.names=T, row.names=F, quote=F, sep="\t")

# Generate more accurate log2 foldchange (LFC) estimates, DESeq2 allows for the shrinkage of the LFC estimates toward zero 
# when the information for a gene is low, which could include:
#   
# * Low counts
# * High dispersion values

# using 'apeglm' for LFC shrinkage. If used in published research, please cite:
# Zhu, A., Ibrahim, J.G., Love, M.I. (2018) Heavy-tailed prior distributions for
# sequence count data: removing the noise and preserving large differences.
# Bioinformatics. https://doi.org/10.1093/bioinformatics/bty895

res_shrink = lfcShrink(dds, coef="morph_thrum_vs_pin", type="apeglm")

gene_ID = row.names(res_shrink)

res_shrink_mod = res_shrink %>% as_data_frame()
res_shrink_mod$gene_ID = gene_ID

write.table(res_shrink_mod, file=paste(out_name, "_DESeq_results_post-shrink.txt", sep=""), col.names=T, row.names=F, quote=F, sep="\t")

# MA plot shows the mean of the normalized counts versus the log2 foldchanges for all genes tested

pdf(file=paste(out_name, "_MA_plots.pdf", sep=""))
par(mfrow=c(2,1))
# MA plot using unshrunken fold changes
plotMA(res, ylim=c(-2,2), main="MA plot - pre-shrink")
# And now the shrunken results:
# MA plot using shrunken fold changes
plotMA(res_shrink, ylim=c(-2,2), main="MA plot - post-shrink")
dev.off()

res_shrink$gene=rownames(res_shrink)

res_slocus_shrink = subset(res_shrink, gene %in% slocus$gene_ID_annotation)

# Save this slocus-specific results
write.table(res_slocus_shrink, file=paste(out_name, "_DESeq_results_slocus_post-shrink.txt", sep=""), col.names=T, row.names=F, quote=F, sep="\t")

# Summarizing results
capture.output(summary(res, alpha = 0.05), file=paste(out_name, "_DESeq_results_slocus_pre-shrink_summary.txt", sep=""))
capture.output(summary(res_shrink, alpha = 0.05), file=paste(out_name, "_DESeq_results_slocus_post-shrink_summary.txt", sep=""))

# Extracting significant differentially expressed genes

# Setting criteria for adjusted p-values. 
padj.cutoff = 1e-6

# Subset to only include differentially-expressed genes: 
res_sig = res_shrink %>%
  data.frame() %>%
  #rownames_to_column(var = "gene") %>%
  as_tibble() %>%
  filter(padj < padj.cutoff) %>%
  arrange(padj)

# Identify genes with significantly higher expression in thrum
res_sig_thrum = subset(res_sig, log2FoldChange >= 2)
res_sig_thrum$morph_in_which_higher = rep("thrum", nrow(res_sig_thrum))

# Identify genes with significantly higher expression in pin
res_sig_pin = subset(res_sig, log2FoldChange <= -2)
res_sig_pin$morph_in_which_higher = rep("pin", nrow(res_sig_pin))

res_sig_thrum_pin = as.data.frame(rbind(res_sig_thrum, res_sig_pin))

# Save these results
write.table(res_sig_thrum_pin, file=paste(out_name, "_DE_sig_genes_thrum_pin.txt", sep=""), col.names=T, row.names=F, quote=F, sep="\t")

# Visualizations

# DESeq2 creates a matrix when you use the counts() function
# Convert normalized_counts to a data frame and transfer the row names to a new column called "gene"
normalized_counts = counts(dds, normalized=T) %>% 
  data.frame() %>%
  rownames_to_column(var="gene") 

# Function to extract normalized counts for each gene
get_norm_counts = function(Norm = x, Gene = "LITEG00000052186") {
  # Reorganize df for plotting and rename counts column
  Norm_gene = subset(Norm, gene == Gene)
  Norm_gene = as.data.frame(t(Norm_gene))
  
  gene_name = noquote(Norm_gene[1, ])
  
  names(Norm_gene) = NULL
  names(Norm_gene) = "Normalized_counts"  # What's the unit? VST is approximately log2 of scaled counts (as the counts become larger it converges to this).
  
  # Add sample name in column
  Norm_gene$NGI_ID = rownames(Norm_gene)
  rownames(Norm_gene) = NULL
  Norm_gene = subset(Norm_gene, NGI_ID != "gene")
  
  # But first, recover NG_ID as column using row information with run ID
  sample_df$NGI_ID = rownames(sample_df)
  
  # Then merge the df to associate each sample with their corresponding morph
  Norm_gene = merge(Norm_gene, sample_df, by = "NGI_ID")
  
  # Add gene name to df and save for plotting
  Norm_gene$gene_ID = rep(gene_name, nrow(Norm_gene))
  
  return(Norm_gene)
  
}

# Create a list of genes names to iterate over
res_sig_thrum_genes = as.list(res_sig_thrum$gene)
res_sig_pin_genes = as.list(res_sig_pin$gene)

# Apply to list of genes significantly upregulated in thrum...
normalized_counts_sig_thrum_genes = lapply(res_sig_thrum_genes, function(x) get_norm_counts(Norm = normalized_counts, Gene = x))
# and downregulated in pin 
normalized_counts_sig_pin_genes = lapply(res_sig_pin_genes, function(x) get_norm_counts(Norm = normalized_counts, Gene = x))

# Test for significant differences between morphs for each of these genes identified as differentially expressed
Wilcox_test = function(set = x, Alternative = "less") {
  # Conduct Wilcox test
  test = wilcox.test(as.numeric(Normalized_counts) ~ morph, data = set, alternative = Alternative)
  pvalue = test$p.value
  gene_ID = unique(set$gene_ID)
  gene_ID_pvalue = as.data.frame(cbind(gene_ID, pvalue))
  return(gene_ID_pvalue)
}

# Thrum
# Test if pin normalized counts are significantly lower (pin results are first in the df, and the function will take that category first for the contrast)
normalized_counts_sig_thrum_genes_pvalue = lapply(normalized_counts_sig_thrum_genes, function(x) Wilcox_test(set = x, Alternative = "less")) 
# Bind into a single df
normalized_counts_sig_thrum_genes_pvalue = bind_rows(normalized_counts_sig_thrum_genes_pvalue) %>% arrange(pvalue) 
normalized_counts_sig_thrum_genes_pvalue$p_adj = p.adjust(normalized_counts_sig_thrum_genes_pvalue$pvalue, method = "fdr", n = length(normalized_counts_sig_thrum_genes_pvalue$pvalue))

normalized_counts_sig_thrum_genes_pvalue = normalized_counts_sig_thrum_genes_pvalue %>% filter(pvalue < 0.05)

write.table(normalized_counts_sig_thrum_genes_pvalue, file=paste(out_name, "_normalized_counts_sig_thrum_genes_pvalue.txt", sep=""), col.names=T, row.names=F, quote=F, sep="\t")

# Subset to keep only genes for which there are significant differences in normalized counts between pin and thrum samples
normalized_counts_sig_thrum_genes_df = bind_rows(normalized_counts_sig_thrum_genes)
normalized_counts_sig_thrum_genes_df = subset(normalized_counts_sig_thrum_genes_df, gene_ID %in% normalized_counts_sig_thrum_genes_pvalue$gene_ID)

# Save it as a df for separate plotting
write.table(normalized_counts_sig_thrum_genes_df, file=paste(out_name, "_normalized_counts_sig_thrum_genes_df.txt", sep=""), col.names=T, row.names=F, quote=F, sep="\t")

# Pin
# Test if pin normalized counts are significantly lower (pin results are first in the df, and the function will take that category first for the contrast)
normalized_counts_sig_pin_genes_pvalue = lapply(normalized_counts_sig_pin_genes, function(x) Wilcox_test(set = x, Alternative = "greater")) 
# Bind into a single df
normalized_counts_sig_pin_genes_pvalue = bind_rows(normalized_counts_sig_pin_genes_pvalue) %>% arrange(pvalue) 
normalized_counts_sig_pin_genes_pvalue$p_adj = p.adjust(normalized_counts_sig_pin_genes_pvalue$pvalue, method = "fdr", n = length(normalized_counts_sig_pin_genes_pvalue$pvalue))

normalized_counts_sig_pin_genes_pvalue = normalized_counts_sig_pin_genes_pvalue %>% filter(pvalue < 0.05)

write.table(normalized_counts_sig_pin_genes_pvalue, file=paste(out_name, "_normalized_counts_sig_pin_genes_pvalue.txt", sep=""), col.names=T, row.names=F, quote=F, sep="\t")

# Subset to keep only genes for which there are significant differences in normalized counts between pin and pin samples
normalized_counts_sig_pin_genes_df = bind_rows(normalized_counts_sig_pin_genes)
normalized_counts_sig_pin_genes_df = subset(normalized_counts_sig_pin_genes_df, gene_ID %in% normalized_counts_sig_pin_genes_pvalue$gene_ID)


# Volcano plots highlighting S-locus-linked genes that are differentially expressed between thrum and pin samples
res_sig_log2 = subset(res_sig, log2FoldChange <= -2 | log2FoldChange >= 2)

DE_slocus = intersect(res_sig_log2$gene, slocus$gene_ID_annotation)

plot_volcano = function(DE_res = x, DE_labs = DE_slocus, tissue = "Pistil", contrast = "Pin - Thrum") {
  
EnhancedVolcano(DE_res,
                lab = rownames(DE_res),
                x = 'log2FoldChange',
                y = 'pvalue', 
                pointSize = 1.5, 
                selectLab = DE_labs,
                col=c('black', 'black', 'black', 'red3'),
                hlineCol = c("gray48", "gray48", "gray48"),
                colAlpha = 1,
                legendLabSize = 10,
                legendPosition = "none",
                labSize = 3.0, 
                #boxedLabels = TRUE,
                #drawConnectors = TRUE,
                pCutoff = padj.cutoff,
                title = tissue,
                subtitle = contrast)+
  theme_classic()+
  theme(
    axis.line.x = element_line(color = "gray48", size = 0.4),
    axis.line.y = element_line(color = "gray48", size = 0.4)
  ) +
  theme(legend.position = "none")
  
}


volcano_pre_shrink = plot_volcano(
  DE_res = res,
  DE_labs = DE_slocus,
  tissue = tissue,
  contrast = "Pin - Thrum - pre-shrink"
) +
  coord_cartesian(xlim = c(-15, 15))

volcano_post_shrink = plot_volcano(
  DE_res = res_shrink,
  DE_labs = DE_slocus,
  tissue = tissue,
  contrast = "Pin - Thrum - post-shrink"
) +
  coord_cartesian(xlim = c(-15, 15))

pdf(file=paste(out_name, "_DESeq_volcano_", tissue, ".pdf", sep=""),
    width = 8,
    height = 8)
ggarrange(
  plotlist = list(volcano_pre_shrink, volcano_post_shrink),
  ncol = 1,
  nrow = 2
)
dev.off()
