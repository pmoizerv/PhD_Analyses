#!/usr/bin/Rscript

# Usage: plotADMIXTURE.r -p <prefix> -i <info file, 2-column file with ind name and population/species name> 
#                        -k <max K value> -l <comma-separated list of populations/species in the order to be plotted>
# This R script makes barplots for K=2 and all other K values until max K (specified with -k). It labels the individuals 
# and splits them into populations or species according to the individual and population/species names in the 2-column file specified with -i.
# The order of populations/species follows the list of populations/species given with -l.
# Usage example: plotADMIXTURE.r -p fileXY -i file.ind.pop.txt -k 4 -pop pop1,pop2,pop3
# In this example, the script would use the files fileXY.2.Q, fileXY.3.Q, fileXY.4.Q to make barplots for the three populations.
# file.ind.pop.txt should contain one line for each individual in the same order as in the admixture files e.g.
# ind1 pop1
# ind2 pop1
# ind3 pop2
# ind4 pop3

# Author: Joana Meier, September 2019

setwd("/Users/juanita/Documents/PhD/distyly_breakdown/04_structure/admixture")

require("MetBrewer")

# Assign the first argument to prefix
prefix="lten_ltri_pops.LG_all.biallelic_snp.inv.pm_0.1.dp_5_200.ab_0.4_0.6.0.masked_high_cov_500bp_1.5x_50.no_miss.biallelic_snp.recode.rename.no_lten_genes_ann.no_ten_17_44.recode.vcf2pca"
#prefix=opt$prefix

outPrefix=prefix

# Get individual names in the correct order
#labels<-read.table(opt$infofile)
labels<-read.table("lten_ltri_popmap_file.txt")

# Name the columns
names(labels)<-c("ind","pop")

# Add a column with population indices to order the barplots
# Use the order of populations provided as the fourth argument (list separated by commas)
populations="lten_pop_06,lten_pop_08,lten_pop_17,lten_pop_21,lten_pop_23,lten_pop_26,lten_pop_32,lten_pop_34,ltri_pop_01,ltri_pop_03,ltri_pop_04,ltri_pop_06,ltri_pop_07,ltri_pop_08,ltri_pop_10,ltri_pop_11"
#labels$n<-factor(labels$pop,levels=unlist(strsplit(opt$populations,",")))
labels$n<-factor(labels$pop,levels=unlist(strsplit(populations,",")))
levels(labels$n)<-c(1:length(levels(labels$n)))
labels$n<-as.integer(as.character(labels$n))

# read in the different admixture output files
K=5
tbl=read.table(paste0(prefix,".",K,".Q"))

# Prepare spaces to separate the populations/species
rep<-as.vector(table(labels$n))
spaces<-0
for(i in 1:length(rep)){spaces=c(spaces,rep(0,rep[i]-1),0.5)}
spaces<-spaces[-length(spaces)]

# Plot the cluster assignments as a single bar for each individual for each K as a separate row
#k_cols=alpha(brewer.pal(n = K, name = "Dark2"), 0.7)
k_cols=met.brewer("Juarez", K)
k_cols=k_cols[1:K]

Populations = gsub("lten_", "L. ten. ", populations)
Populations = gsub("ltri_", "L. tri. ", Populations)
Populations = gsub("pop_", "pop. ", Populations)

pdf(file=paste0(outPrefix, "_K", K, ".pdf"), width = 25, height = 6)
# Plot minK
bp<-barplot(t(as.matrix(tbl[order(labels$n),])), col=k_cols, xaxt="n", border=NA,ylab=paste0("K=",K),yaxt="n",space=spaces)
axis(3,at=bp,labels=labels$ind[order(labels$n)],las=2,tick=F,cex=0.1)
axis(1, las=2, cex=0.1, at=c(which(spaces==0.5),bp[length(bp)])-diff(c(1,which(spaces==0.5),bp[length(bp)]))/2,
     labels=unlist(strsplit(Populations,",")))
dev.off()
