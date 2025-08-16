library("ape")
library("pegas")
library(graphics)
library(utils) 
library(methods)
library("adegenet")
library("ggplot2")

?pegas::plot.haploNet

#### TSS1 ####

# Load data
setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Haplotype_network_reconstruction/MSA_both_species/TSS1/")

TSS1 = read.dna(file="TSS1_names_spe.fasta",format="fasta")
table(rownames(TSS1))

TSS1_dist <- dist.dna(TSS1)

# Haplotypes
TSS1_haplotypes_div = hap.div(TSS1) #[1] 0.6546356

TSS1_haplotypes = haplotype(TSS1)
summary(TSS1_haplotypes)
print(TSS1_haplotypes)

plot(TSS1_haplotypes, xlab = "Haplotype", ylab = "Number")

# Haplotypes network
TSS1_haplotypes_net = haploNet(TSS1_haplotypes)
plot(TSS1_haplotypes_net)

ind.hap<-with(
  stack(setNames(attr(TSS1_haplotypes, "index"), rownames(TSS1_haplotypes))), 
  table(hap=ind, pop=rownames(TSS1)[values])
)

countHap <- function(hap = TSS1_haplotypes, dna = TSS1){
  with(
    stack(setNames(attr(hap, "index"), rownames(hap))),
    table(hap = ind, pop = attr(dna, "dimnames")[[1]][values])
  )
}
countHap(TSS1_haplotypes, TSS1)


col.vec <- adjustcolor(col = c("#33CCCC","#FF99CC"), alpha=0.8)

pdf(file = "TSS1_haplonet.pdf",  
    width = 4,
    height = 8)

plot(TSS1_haplotypes_net, 
     #asp = -50,
     size=attr(TSS1_haplotypes_net, "freq"), 
     scale.ratio=10,
     labels=F,
     #pie = countHap(),
     pie=ind.hap, 
     bg=col.vec, 
     fg="white", 
     fast = T,
     #legend = c(-100, 0),
     cex=1)

title(main = "Haplotype Network Plot\n for TSS1",
      line = 0, 
      col.main= "black", 
      cex.main=1.5)

dev.off()



#### WRD44 ####

# Load data
setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Haplotype_network_reconstruction/MSA_both_species/WRD44/")

WRD44 = read.dna(file="WRD44_names_spe_pops.fasta",format="fasta")
table(rownames(WRD44))

WRD44_dist <- dist.dna(WRD44)

# Haplotypes
WRD44_haplotypes_div = hap.div(WRD44) #[1] 0.7338522

WRD44_haplotypes = haplotype(WRD44)
summary(WRD44_haplotypes)

plot(WRD44_haplotypes, xlab = "Haplotype", ylab = "Number")

# Haplotype network
WRD44_haplotypes_net = haploNet(WRD44_haplotypes)
plot(WRD44_haplotypes_net)

ind.hap<-with(
  stack(setNames(attr(WRD44_haplotypes, "index"), rownames(WRD44_haplotypes))), 
  table(hap=ind, pop=rownames(WRD44)[values])
)


countHap <- function(hap = TSS1_haplotypes, dna = TSS1){
  with(
    stack(setNames(attr(hap, "index"), rownames(hap))),
    table(hap = ind, pop = attr(dna, "dimnames")[[1]][values])
  )
}
countHap(WRD44_haplotypes, WRD44)

col.vec <- adjustcolor(col = c("#33CCCC","#FF99CC"), alpha=0.8)

pdf(file = "WRD44_haplonet.pdf",  
    width = 8,
    height = 8)

plot(WRD44_haplotypes_net, 
     asp = -200,
     size=attr(WRD44_haplotypes_net, "freq"), 
     scale.ratio=3,
     labels=F,
     #pie = countHap(),
     pie=ind.hap, 
     bg=col.vec, 
     fg="white", 
     fast = T,
     #legend = c(-100, 0),
     cex=0.8)

title(main = "Haplotype Network Plot\n for WRD44",
      line = 0, 
      col.main= "black", 
      cex.main=1.5)

dev.off()
