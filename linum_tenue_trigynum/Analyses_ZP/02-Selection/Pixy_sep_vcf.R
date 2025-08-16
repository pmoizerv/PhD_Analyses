
# Load libraries
# List of rrquired libraries
library("data.table")
library("stringr")
library("ggplot2")
library("tidyverse")
library("dplyr")
library("qqman")
library("readr")
library("ggrepel")
library("RColorBrewer")
library("kableExtra")
library("ggpubr")
library("FSA")
library("ggpubr")
library("ggsignif")
library("grid")

genome_size_Mb=702 # 702 Mb = approximate size of the assembled haploid genome (for FROH estimates).
sample_pop="lten_ltri_pops_sample_ID_224.txt" # Sample ID and their corresponding population "sample_01"\t"pop_A"


### Load the files for Ltenue ####
setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Selection/Pixy/Sep_vcf/Lten_to_Lten/")

# Input files / arguments:
file_string_Lten="_pi.txt"

# files matching string: 
file_string_match_Lten=sort(list.files(pattern=file_string_Lten))

# Grep files with pi estimates for 0 and 4fold sites
pi_gene_Lten=grep("fold", file_string_match_Lten, value=T)

# Load file for pi estimates: 
pi_gene_Lten_ls=lapply(pi_gene_Lten, function(x) fread(x, header=T))
pi_gene_Lten_ls=setNames(pi_gene_Lten_ls, pi_gene_Lten)
pi_gene_Lten_df=bind_rows(pi_gene_Lten_ls, .id = "file")

# Add site information to df
pi_gene_Lten_df_deg= pi_gene_Lten_df %>%
  mutate(site = case_when(grepl("0fold", file) ~ "0fold",
                          grepl("4fold", file, ignore.case = TRUE) ~ "4fold"))
pi_gene_Lten_df_deg=subset(pi_gene_Lten_df_deg, select = -c(file))

# Remove sites with "NA"
pi_gene_Lten_df_deg = pi_gene_Lten_df_deg %>% drop_na()



### Load the files for Ltrig ####
setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Selection/Pixy/Sep_vcf/Ltri_to_Ltri/")

# Input files / arguments:
file_string_Ltri="_pi.txt"

# files matching string: 
file_string_match_Ltri=sort(list.files(pattern=file_string_Ltri))

# Grep files with pi estimates for 0 and 4fold sites
pi_gene_Ltri=grep("fold", file_string_match_Ltri, value=T)

# Load file for pi estimates: 
pi_gene_Ltri_ls=lapply(pi_gene_Ltri, function(x) fread(x, header=T))
pi_gene_Ltri_ls=setNames(pi_gene_Ltri_ls, pi_gene_Ltri)
pi_gene_Ltri_df=bind_rows(pi_gene_Ltri_ls, .id = "file")

# Add site information to df
pi_gene_Ltri_df_deg= pi_gene_Ltri_df %>%
  mutate(site = case_when(grepl("0fold", file) ~ "0fold",
                          grepl("4fold", file, ignore.case = TRUE) ~ "4fold"))
pi_gene_Ltri_df_deg=subset(pi_gene_Ltri_df_deg, select = -c(file))

# Remove sites with "NA"
pi_gene_Ltri_df_deg = pi_gene_Ltri_df_deg %>% drop_na()



### Merge the files to have one df for both species ####
setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Selection/Pixy/Sep_vcf/")
pi_gene_df_deg = bind_rows(pi_gene_Ltri_df_deg,pi_gene_Lten_df_deg)
pi_gene_df_deg= pi_gene_df_deg %>%
  mutate(specie = case_when(grepl("ltri", pop) ~ "Ltrigynum",
                          grepl("lten", pop, ignore.case = TRUE) ~ "Ltenue"))
# Rename pops for figures
pi_gene_df_deg$Pop = gsub("lten_", "L. ten. - ", pi_gene_df_deg$pop)
pi_gene_df_deg$Pop = gsub("ltri_", "L. tri. - ", pi_gene_df_deg$Pop)
pi_gene_df_deg$Pop = gsub("pop_", "pop. ", pi_gene_df_deg$Pop)



### **Fig 1.** Distribution of estimates of *pi* for 0- and 4-fold sites for each population ####
max_pi = max(pi_gene_df_deg$avg_pi)/5

# 1 file per pop 
pi_gene_deg_pop=split(pi_gene_df_deg, pi_gene_df_deg$pop)

# Sites count for each pop 
plot_pi_sites=function(x) {
  ggplot(x, aes(avg_pi, fill=site)) +
    geom_histogram(position="identity", alpha=0.4, bins = 200)+
    theme_classic()+
    scale_fill_manual(values=c("#b2182b", "#2166ac"))+
    xlab(expression(paste("Mean ", pi)))+
    ggtitle(unique(x$Pop))+
    scale_x_continuous(limits = c(0, max_pi))+
    #scale_y_continuous(expand = c(0, 0), limits = c(0, 300))+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4)) 
}

plot_pi_0fold_4fold = lapply(pi_gene_deg_pop, function(x) plot_pi_sites(x))
plot_pi_0fold_4fold = ggarrange(
  plotlist = plot_pi_0fold_4fold,
  ncol = 4,
  nrow = 4,
  labels = "auto",
  common.legend = T)

plot_pi_0fold_4fold

ggsave(
  filename = "pi_0fold_4fold_hist_noscale.pdf",
  width = 12,
  height = 12
)



### **Fig 2.** Comparison of *pi* estimates for 0- and 4-fold sites for each population ####
plot_pi_sites_box=function(x) {
  ggplot(x, aes(x=site, y=avg_pi, fill=site))+
    geom_boxplot(alpha=0.5)+
    theme_classic()+
    scale_fill_manual(values=c("#e7298a", "#66a61e"))+
    ylab(expression(paste("Mean ", pi)))+
    ggtitle(unique(x$pop))+
    scale_y_continuous(limits = c(0, 0.05))
}

plot_pi_sites_box_0fold_4fold = lapply(pi_gene_deg_pop, function(x) plot_pi_sites_box(x))

ggarrange(
  plotlist = plot_pi_sites_box_0fold_4fold,
  ncol = 4,
  nrow = 4,
  labels = "auto",
  common.legend = T)

ggsave(
  filename = "pi_0fold_4fold_boxplot_per_pop.pdf",
  width = 12,
  height = 12
)



### **Fig. 3.** Plot 0- and 4-fold pi independently in violin shape ####
plot_pi_sites_box_violin = function(x) {
  ggplot(x, aes(
    x = site,
    y = as.numeric(avg_pi),
    fill = site
  )) +
    geom_violin(width = 1,  alpha = 0.3, color= NA) +
    geom_boxplot(color = "gray48",
                 outlier.alpha = NA,
                 outlier.shape = NA,
                 alpha = 0.5,
                 width=0.06,
                 lwd=0.3) +
    geom_signif(comparisons = list(c("0fold", "4fold")), map_signif_level=TRUE, y_position = 0.04, 
                tip_length = 0.002, color = "gray48") +
    theme_classic() +
    theme(text = element_text(size = 9)) +
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4)) +
    ylab(expression(paste("Mean ", pi)))+
    xlab(NULL)+
    ggtitle(unique(x$Pop))+
    #ylim(c(0, 0.1))+
    scale_fill_manual(
      values = c("#b2182b", "#2166ac"),
      name = "Degeneracy") + 
    scale_color_manual(values = c("#b2182b", "#2166ac"))
  
}

plot_pi_sites_box_violin_plots = lapply(pi_gene_deg_pop, function(x) plot_pi_sites_box_violin(x))

ggarrange(
  plotlist = plot_pi_sites_box_violin_plots,
  ncol = 4,
  nrow = 4,
  labels = "auto",
  common.legend = T)

ggsave(
  filename = "pin_pis_comp_per_pop.pdf",
  width = 8,
  height = 10
)



### Summary stats 0- and 4-fold sites ####
pi_gene_df_deg$pop_site=paste(pi_gene_df_deg$pop, pi_gene_df_deg$site, sep="_")

# Sep per site
pi_gene_df_deg_pop_site=split(pi_gene_df_deg, pi_gene_df_deg$pop_site)

summ_avg_pi = function(x) {
  y = x %>%
    group_by(pop_site) %>%
    summarize(
      Mean = mean(avg_pi, na.rm = T),
      Median = median(avg_pi, na.rm = T),
      sd = sd(avg_pi, na.rm = T),
      q1 = quantile(avg_pi, 0.25, na.rm = T),
      q2 = quantile(avg_pi, 0.50, na.rm = T),
      q3 = quantile(avg_pi, 0.75, na.rm = T)
    )
  return(y)
}

summ_avg_pi_pop_site=lapply(pi_gene_df_deg_pop_site, function(x) summ_avg_pi(x))

pi_gene_df_deg_pop_site=bind_rows(summ_avg_pi_pop_site, .id = "pop_site")

kable(pi_gene_df_deg_pop_site, digits=4, caption="Table 1. pi estimates for 0- and 4-fold sites, all populations") %>%
  kable_classic(full_width = T, html_font = "Helvetica")

pi_gene_df_deg_pop_site
pi_gene_df_deg_pop_site= pi_gene_df_deg_pop_site %>%
  mutate(site = case_when(grepl("0fold", pop_site) ~ "Ofold",
                          grepl("4fold", pop_site, ignore.case = TRUE) ~ "4fold"),
         spe = case_when(grepl("lten", pop_site) ~ "Lten",
                         grepl("ltri", pop_site) ~ "Ltri"))

write.table(pi_gene_df_deg_pop_site, file = "pin_pis_summ.txt", col.names = T, row.names = F, quote = F, sep ="\t")



### **Fig. 4.** Test for differences in medianes betw Lten and Ltryg pops - sep for 0 and 4 fold positions ####

# Sort the table
pi_gene_df_deg_pop_site = pi_gene_df_deg_pop_site[order(pi_gene_df_deg_pop_site$spe),]
pi_gene_df_deg_pop_site = pi_gene_df_deg_pop_site[order(pi_gene_df_deg_pop_site$site),]

# Subset the table
fold4 = pi_gene_df_deg_pop_site[1:16,] ; fold0 = pi_gene_df_deg_pop_site[17:32,] 

# Wilcoxon test
res0fold_mean <- wilcox.test(Mean ~ spe, data = fold0, exact = F) ; res0fold_mean
res4fold_mean <- wilcox.test(Mean ~ spe, data = fold4, exact = F) ; res4fold_mean
res0fold_median <- wilcox.test(Median ~ spe, data = fold0, exact = F) ; res0fold_median
res4fold_median <- wilcox.test(Median ~ spe, data = fold4, exact = F) ; res4fold_median

# plot the results
signif <- grobTree(textGrob("***", x=0.48,  y=0.94, hjust=0, gp=gpar(col="gray48", fontsize=10, fontface="bold")))

plot0fold = ggplot(fold0, aes(x = spe, y = Mean, fill = spe)) +
  geom_boxplot(color = "gray48",outlier.shape = NA,alpha = 1, width=0.1) +
  theme_classic()+
  ylim(0,0.04)+
  theme(text = element_text(size = 12)) +
  theme(axis.line.x = element_line(color = "gray48", size = 0.4),
        axis.line.y = element_line(color = "gray48", size = 0.4)) +
  ylab(expression(paste("Mean 0-fold ", pi)))+ xlab(NULL) +
  theme(axis.text.x = element_text(angle = 90))+
  scale_fill_manual(values = c("#66c2a5", "#e78ac3"),name = "Species",labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(values = c("#66c2a5", "#e78ac3"))+
  theme(axis.text.x=element_blank()) +
  geom_segment(aes(x = 1, y = 0.039, xend = 2, yend = 0.039), size = 0.4, colour = "gray48") + annotation_custom(signif)

plot4fold = ggplot(fold4, aes(x = spe, y = Mean, fill = spe)) +
  geom_boxplot(color = "gray48",outlier.shape = NA,alpha = 1, width=0.1) +
  theme_classic()+
  ylim(0,0.04)+
  theme(text = element_text(size = 12)) +
  theme(axis.line.x = element_line(color = "gray48", size = 0.4),
        axis.line.y = element_line(color = "gray48", size = 0.4)) +
  ylab(expression(paste("Mean 4-fold ", pi)))+ xlab(NULL) +
  theme(axis.text.x = element_text(angle = 90))+
  scale_fill_manual(values = c("#66c2a5", "#e78ac3"),name = "Species",labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(values = c("#66c2a5", "#e78ac3"))+
  theme(axis.text.x=element_blank()) +
  geom_segment(aes(x = 1, y = 0.039, xend = 2, yend = 0.039), size = 0.4, colour = "gray48") + annotation_custom(signif)

ggarrange(plotlist = list(plot4fold, plot0fold),
          ncol = 2, nrow = 1,
          labels = "auto",
          common.legend = T)
ggsave(
  filename = "Mean_0fold_4fold_sep.pdf",
  width = 6,
  height =7
)



### piN/piS estimation for all pops + all pos & removal of sites with 4fold est = 0 ####


est_pin2pis=function(x) {
  x$locus=paste(x$chromosome, x$window_pos_1, x$window_pos_2, sep="_") # Create locus ID
  x_ls=split(x, x$site)   # Split per site type (0- and 4-fold)
  x_df=merge(x_ls[[1]], x_ls[[2]], by="locus")  # Bind into a single df
  x_df=subset(x_df, !(avg_pi.y == 0))   # Exclude sites 4-fold pi == 0
  x_df$pin2pis=x_df$avg_pi.x/x_df$avg_pi.y   # Estimate piN/piS
  return(x_df)
}
# Create list of df per population
pi_gene_deg_pop=split(pi_gene_df_deg, pi_gene_df_deg$pop)
# Apply function to all populations & all positions
pin2pis_pop_ls=lapply(pi_gene_deg_pop, function(x) est_pin2pis(x))

# Count how many genes left after filtering for 4fold = 0
for(i in 1:16) {
  Nb_init = length(unique(pi_gene_deg_pop[[i]]$locus_id))
  Nb_filt = length(unique(pin2pis_pop_ls[[i]]$locus))
  diff = as.integer(Nb_init) - as.integer(Nb_filt)
  print(paste(unique(pi_gene_deg_pop[[i]]$pop),",",Nb_init,",",Nb_filt,",",diff))
}

# Add the species info for the new plot after filtering 
pin2pis_pop_df=rbindlist(pin2pis_pop_ls)
pin2pis_pop_df = pin2pis_pop_df %>%
  mutate(species = case_when(grepl("lten", pop.x) ~ "lten",
                             grepl("ltri", pop.x, ignore.case = TRUE) ~ "ltri"),
         species_name = case_when(grepl("lten", pop.x) ~ "L. tenue",
                                  grepl("ltri", pop.x, ignore.case = TRUE) ~ "L. trigynum"))
pin2pis_pop_df$Pop = gsub("lten_", "L. ten. - ", pin2pis_pop_df$pop.x)
pin2pis_pop_df$Pop = gsub("ltri_", "L. tri. - ", pin2pis_pop_df$Pop)
pin2pis_pop_df$Pop = gsub("pop_", "pop. ", pin2pis_pop_df$Pop)


### Keep only genes with estimates of 0 & 4 fold in all pop ####

# Create loci IDs
pi_gene_df_deg$locus_id = paste(pi_gene_df_deg$chromosome, pi_gene_df_deg$window_pos_1, pi_gene_df_deg$window_pos_2, sep="_")

## Within each species: for which loci do we have piN and piS estimates that can be compared?
## For each pop, should be 2 records: 0- and 4-fold sites 
## ==> Genes to be included should have est for both sites + across all pop within sp. 
# 1 df per species
pi_gene_df_deg_sp_ls = split(pi_gene_df_deg, pi_gene_df_deg$specie) #23 076 loci Ltenue / 40 242 Ltrig
# Nb of pop * 2 (as 2 est)
No_records_lten = length(unique(pi_gene_df_deg_sp_ls$Ltenue$pop)) * 2
No_records_ltri = length(unique(pi_gene_df_deg_sp_ls$Ltrigynum$pop)) * 2
# count how many records per locus - should be 16 
locus_id_lten = as.data.frame(table(pi_gene_df_deg_sp_ls$Ltenue$locus_id))
locus_id_ltri = as.data.frame(table(pi_gene_df_deg_sp_ls$Ltrigynum$locus_id))
# subset to keep only the locus for which 16 estimates were recorded
locus_id_lten_keep = subset(locus_id_lten, Freq == No_records_lten) #22 474 loci
locus_id_ltri_keep = subset(locus_id_ltri, Freq == No_records_ltri) #38 928 loci
# Keep only loci present across all pops for both 0- and 4-fold sites (subset by their name)
pi_gene_df_deg_sp_lten = subset(pi_gene_df_deg_sp_ls$Ltenue, locus_id %in% locus_id_lten_keep$Var1)
pi_gene_df_deg_sp_ltri = subset(pi_gene_df_deg_sp_ls$Ltrigynum, locus_id %in% locus_id_ltri_keep$Var1)

# Bind into a single df
pi_gene_df_deg_sp_lten_ltri = as.data.frame(rbind(pi_gene_df_deg_sp_lten, pi_gene_df_deg_sp_ltri))

# Split per site category
pi_gene_df_deg_sp_lten_ltri_site_ls = split(pi_gene_df_deg_sp_lten_ltri, pi_gene_df_deg_sp_lten_ltri$site)


### **Fig.5.** Plot 0 & 4 fold sep, for all pops ####
pi_0fold_pop_all = ggplot(pi_gene_df_deg_sp_lten_ltri_site_ls[[1]], aes(
  x = Pop,
  y = as.numeric(avg_pi),
  fill = specie)) +
  geom_violin(width = 1,  alpha = 0.3, color= NA) +
  geom_boxplot(color = "gray48",
               outlier.shape = NA,
               alpha = 1,
               width=0.1) +
  theme_classic() +
  theme(text = element_text(size = 12)) +
  theme(
    axis.line.x = element_line(color = "gray48", size = 0.4),
    axis.line.y = element_line(color = "gray48", size = 0.4)
  ) +
  ylab(expression(paste("Mean 0-fold ", pi)))+
  xlab(NULL) +
  theme(axis.text.x = element_text(angle = 90))+
  scale_fill_manual(
    values = c("#66c2a5", "#e78ac3"),
    name = "Species",
    labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(
    values = c("#66c2a5", "#e78ac3"))+
  theme(axis.text.x=element_blank())+
  scale_y_continuous(limits = c(0, 8E-03), labels = function(x) format(x, scientific = TRUE))

pi_4fold_pop_all = ggplot(pi_gene_df_deg_sp_lten_ltri_site_ls[[2]], aes(
  x = Pop,
  y = as.numeric(avg_pi),
  fill = specie)) +
  geom_violin(width = 1,  alpha = 0.3, color= NA) +
  geom_boxplot(color = "gray48",
               outlier.shape = NA,
               alpha = 1,
               width=0.1) +
  theme_classic() +
  theme(text = element_text(size = 12)) +
  theme(
    axis.line.x = element_line(color = "gray48", size = 0.4),
    axis.line.y = element_line(color = "gray48", size = 0.4)
  ) +
  ylab(expression(paste("Mean 4-fold ", pi)))+
  xlab(NULL) +
  theme(axis.text.x = element_text(angle = 90))+
  scale_fill_manual(
    values = c("#66c2a5", "#e78ac3"),
    name = "Species",
    labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(
    values = c("#66c2a5", "#e78ac3"))+
  scale_y_continuous(limits = c(0, 8E-03), labels = function(x) format(x, scientific = TRUE))

ggarrange(
  plotlist = list(pi_0fold_pop_all, pi_4fold_pop_all),
  ncol = 1,
  nrow = 2,
  labels = "auto",
  common.legend = T)

ggsave(
  filename = "pin_pis_comp_sp.pdf",
  width = 6,
  height = 8
)


### **Fig.6.** Plot 0 & 4 fold sep, for all pops + without the 4fold = 0 ####
pi_0fold_pop_all = ggplot(pin2pis_pop_df, aes(
  x = Pop.x,
  y = as.numeric(avg_pi.x),
  fill = species)) +
  geom_violin(width = 1,  alpha = 0.3, color= NA) +
  geom_boxplot(color = "gray48",
               outlier.shape = NA,
               alpha = 1,
               width=0.1) +
  theme_classic() +
  theme(text = element_text(size = 12)) +
  theme(
    axis.line.x = element_line(color = "gray48", size = 0.4),
    axis.line.y = element_line(color = "gray48", size = 0.4)
  ) +
  ylab(expression(paste("Mean 0-fold ", pi)))+
  xlab(NULL) +
  theme(axis.text.x = element_text(angle = 90))+
  scale_fill_manual(
    values = c("#66c2a5", "#e78ac3"),
    name = "Species",
    labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(
    values = c("#66c2a5", "#e78ac3"))+
  theme(axis.text.x=element_blank())+
  scale_y_continuous(limits = c(0, 8E-03), labels = function(x) format(x, scientific = TRUE))

pi_4fold_pop_all = ggplot(pin2pis_pop_df, aes(
  x = Pop.y,
  y = as.numeric(avg_pi.y),
  fill = species)) +
  geom_violin(width = 1,  alpha = 0.3, color= NA) +
  geom_boxplot(color = "gray48",
               outlier.shape = NA,
               alpha = 1,
               width=0.1) +
  theme_classic() +
  theme(text = element_text(size = 12)) +
  theme(
    axis.line.x = element_line(color = "gray48", size = 0.4),
    axis.line.y = element_line(color = "gray48", size = 0.4)
  ) +
  ylab(expression(paste("Mean 4-fold ", pi)))+
  xlab(NULL) +
  theme(axis.text.x = element_text(angle = 90))+
  scale_fill_manual(
    values = c("#66c2a5", "#e78ac3"),
    name = "Species",
    labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(
    values = c("#66c2a5", "#e78ac3"))+
  scale_y_continuous(limits = c(0, 8E-03), labels = function(x) format(x, scientific = TRUE))

ggarrange(
  plotlist = list(pi_0fold_pop_all, pi_4fold_pop_all),
  ncol = 1,
  nrow = 2,
  labels = "auto",
  common.legend = T)

ggsave(
  filename = "pin_pis_comp_sp_after_filter_pi4=0.pdf",
  width = 6,
  height = 8
)

### **Fig.7.** Compare *pi*N/*pi*S between populations ####
pin2pis_pop_df_plot = ggplot(pin2pis_pop_df, aes(
  x = Pop,
  y = as.numeric(pin2pis),
  fill = species
)) +
  geom_violin(width = 0.9,  alpha = 0.3, color= NA) +
  geom_boxplot(color = "gray48",
               outlier.alpha = 0.2,
               outlier.size = 0.5,
               alpha = 1,
               width=0.2) +
  theme_classic() +
  theme(text = element_text(size = 14)) +
  theme(
    axis.line.x = element_line(color = "gray48", size = 0.4),
    axis.line.y = element_line(color = "gray48", size = 0.4)
  ) +
  ylab(expression(paste(pi, "N/", pi, "S"))) +
  xlab(NULL) +
  theme(axis.text.x = element_text(angle = 90))+
  ylim(c(0, 2))+
  scale_fill_manual(
    values = c("#66c2a5", "#e78ac3"),
    name = "Species",
    labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(
    values = c("#66c2a5", "#e78ac3"))

pdf(file = "pin2pis_comp.pdf", width = 8, height = 6)
pin2pis_pop_df_plot
dev.off()

### Keep only genes with estimations of piN/piS in all pop of a species ####

# Obtain list of genes that were obtained for all populations simultaneously...
locus_tab=as.data.frame(table(pin2pis_pop_df$locus))

## Subset to keep only genes with pi estimates in all populations (so 16)
## Identify genes with estimates in all pops within species
total_pops=length(unique(pin2pis_pop_df$pop.x))
# 1 df per spe
pin2pis_pop_df_sp = split(pin2pis_pop_df, pin2pis_pop_df$species) #20 831 for Ltenue & 20 226 for Ltri
# Count No. pops per species
No_lten_pop=length(unique(pin2pis_pop_df_sp$lten$pop.x))
No_ltri_pop=length(unique(pin2pis_pop_df_sp$ltri$pop.x))
# Count No. of occurrences of each gene within species 
locus_tab_lten=as.data.frame(table(pin2pis_pop_df_sp$lten$locus))
locus_tab_ltri=as.data.frame(table(pin2pis_pop_df_sp$ltri$locus))
# Subset to keep genes present in all the pops (so Freq = 8)
locus_tab_lten_all=subset(locus_tab_lten, Freq == No_lten_pop) #13 983
locus_tab_ltri_all=subset(locus_tab_ltri, Freq == No_ltri_pop) #1 526
# Subset each df (per species) to keep only loci with estimates in all populations = create new df per spe
pin2pis_pop_df_sp_lten = pin2pis_pop_df_sp$lten
pin2pis_pop_df_sp_ltri = pin2pis_pop_df_sp$ltri
# Keep only genes present across all pops
locus_tab_lten_all = locus_tab_lten_all$Var1
pin2pis_pop_df_sp_lten_all = subset(pin2pis_pop_df_sp_lten, locus %in% locus_tab_lten_all) # 13 983 loci
locus_tab_ltri_all = locus_tab_ltri_all$Var1
pin2pis_pop_df_sp_ltri_all = subset(pin2pis_pop_df_sp_ltri, locus %in% locus_tab_ltri_all) # 1 526 loci

# Put them together again
pin2pis_pop_df_sp_lten_ltri_all = as.data.frame(rbind(pin2pis_pop_df_sp_lten_all, pin2pis_pop_df_sp_ltri_all))
# Rename pops + add species infos
pin2pis_pop_df_sp_lten_ltri_all = pin2pis_pop_df_sp_lten_ltri_all %>%
  mutate(species = case_when(grepl("lten", pop.x) ~ "L. tenue",
                             grepl("ltri", pop.x, ignore.case = TRUE) ~ "L. trigynum"))
pin2pis_pop_df_sp_lten_ltri_all$Pop = gsub("lten_", "L. ten. - ", pin2pis_pop_df_sp_lten_ltri_all$pop.x)
pin2pis_pop_df_sp_lten_ltri_all$Pop = gsub("ltri_", "L. tri. - ", pin2pis_pop_df_sp_lten_ltri_all$Pop)
pin2pis_pop_df_sp_lten_ltri_all$Pop = gsub("pop_", "pop. ", pin2pis_pop_df_sp_lten_ltri_all$Pop)

### **Fig.8.** Compare *pi*N/*pi*S between species ####
pin2pis_pop_df_sp_lten_ltri_all_plot = ggplot(pin2pis_pop_df_sp_lten_ltri_all, aes(
  x = Pop,
  y = as.numeric(pin2pis),
  fill = species
)) +
  geom_violin(width = 0.9,  alpha = 0.3, color= NA) +
  geom_boxplot(color = "gray48",
               outlier.alpha = 0.2,
               outlier.size = 0.5,
               alpha = 1,
               width=0.2) +
  theme_classic() +
  theme(text = element_text(size = 14)) +
  theme(
    axis.line.x = element_line(color = "gray48", size = 0.4),
    axis.line.y = element_line(color = "gray48", size = 0.4)
  ) +
  ylab(expression(paste(pi, "N/", pi, "S"))) +
  xlab(NULL) +
  theme(axis.text.x = element_text(angle = 90))+
  ylim(c(0, 2))+
  scale_fill_manual(
    values = c("#66c2a5", "#e78ac3"),
    name = "Species",
    labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(
    values = c("#66c2a5", "#e78ac3"))

pdf(file = "pin2pis_comp_within_sp_pop.pdf", width = 8, height = 6)
pin2pis_pop_df_sp_lten_ltri_all_plot
dev.off()

### Summary *pi*N/*pi*S estimates per pop ####
summ_avg_pin2pis = function(x) {
  y = x %>%
    summarise(
      Mean = mean(pin2pis, na.rm = T),
      Median = median(pin2pis, na.rm = T),
      sd = sd(pin2pis, na.rm = T),
      q1 = quantile(pin2pis, 0.25, na.rm = T),
      q2 = quantile(pin2pis, 0.50, na.rm = T),
      q3 = quantile(pin2pis, 0.75, na.rm = T)
    )
  return(y)
}

summ_avg_pin2pis_pop=lapply(pin2pis_pop_ls, function(x) summ_avg_pin2pis(x))

summ_avg_pin2pis_pop_df=bind_rows(summ_avg_pin2pis_pop, .id = "pop")

kable(summ_avg_pin2pis_pop_df, digits=4, caption="Table 2. piN/piS estimates for all populations") %>%
  kable_classic(full_width = T, html_font = "Helvetica")

write.table(summ_avg_pin2pis_pop_df, file = "pin2pis_summ.txt", col.names = T, row.names = F, quote = F, sep ="\t")



### Kruskal-Wallis and Dunn test ####

## Dunn test to compare gene set common within each pop 
# 1 df per pop
pin2pis_pop_df_ls = split(pin2pis_pop_df, pin2pis_pop_df$pop.x)
# estimates piN/piS summ per pop
summ_avg_pin2pis_pop = lapply(pin2pis_pop_df_ls, function(x) summ_avg_pin2pis(x))
# make 1 df with estimates for all pop
summ_avg_pin2pis_pop_df = bind_rows(summ_avg_pin2pis_pop, .id = "pop")
kable(summ_avg_pin2pis_pop_df, digits=4, caption="Table 3. piN/piS estimates for for genes common within each pop") %>%
  kable_classic(full_width = T, html_font = "Helvetica")
# Formally test for significant differences between populations
kruskal.test(pin2pis ~ pop.x, data = pin2pis_pop_df)
# Perform Dunn's Test with Bonferroni correction for p-values
dunn_pin2pis = dunnTest(pin2pis ~ pop.x,
                        data = pin2pis_pop_df,
                        method = "by")
write.table(dunn_pin2pis$res, file = "pin2pis_dunn_test_by.txt", col.names = T, row.names = F, quote = F, sep ="\t")

## Dunn test to compare gene set common within each species
# 1 df per pop 
pin2pis_pop_df_sp_lten_ltri_all_ls = split(pin2pis_pop_df_sp_lten_ltri_all, pin2pis_pop_df_sp_lten_ltri_all$Pop)
# estimates piN/piS per pop
pin2pis_pop_df_sp_lten_ltri_all_summ = lapply(pin2pis_pop_df_sp_lten_ltri_all_ls, function(x) summ_avg_pin2pis(x))
# make 1 big df
pin2pis_pop_df_sp_lten_ltri_all_summ = bind_rows(pin2pis_pop_df_sp_lten_ltri_all_summ, .id = "pop")
kable(pin2pis_pop_df_sp_lten_ltri_all_summ, digits=4, caption="Table 3.2. piN/piS estimates for genes common within each specie") %>%
  kable_classic(full_width = T, html_font = "Helvetica")
# Formally test for significant differences between populations
kruskal.test(pin2pis ~ Pop, data = pin2pis_pop_df_sp_lten_ltri_all)
# Perform Dunn's Test with Bonferroni correction for p-values
dunn_pin2pis = dunnTest(pin2pis ~ Pop,
                        data = pin2pis_pop_df_sp_lten_ltri_all,
                        method = "by")
write.table(dunn_pin2pis$res, file = "pin2pis_dunn_test_comp_within_sp_pop_by.txt", col.names = T, row.names = F, quote = F, sep ="\t")


