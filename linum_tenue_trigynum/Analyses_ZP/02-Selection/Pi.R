# List of rrquired libraries
library("data.table") ; library("stringr");library("ggplot2");library("tidyverse")
library("dplyr");library("qqman");library("readr");library("ggrepel");library("RColorBrewer");library("kableExtra")
library("ggpubr");library("FSA");library("IRanges");library("ggpubr");library("ggsignif");library("grid")
library("gridExtra")


#### L.TRIGYNUM ####

## Load the files for Ltrig 
setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Window_Pi/Ltri_to_Ltri/")
file_string_ltri="Ltri_pop_"
file_string_ltri_match=sort(list.files(pattern=file_string_ltri))
Pi_pops_ltri=grep("pi", file_string_ltri_match, value=T)
Pi_pops_ltri_ls=lapply(Pi_pops_ltri, function(x) fread(x, header=T))
Pi_pops_ltri_ls=setNames(Pi_pops_ltri_ls, Pi_pops_ltri)
Pi_pops_ltri_df=bind_rows(Pi_pops_ltri_ls, .id = "file")

## Add pops information to the df
Pi_pops_ltri_df_deg= Pi_pops_ltri_df %>%
  mutate(pop = case_when(grepl("pop_01", file) ~ "Ltri_pop_01",
                         grepl("pop_03", file, ignore.case = TRUE) ~ "Ltri_pop_03",
                         grepl("pop_04", file, ignore.case = TRUE) ~ "Ltri_pop_04",
                         grepl("pop_06", file, ignore.case = TRUE) ~ "Ltri_pop_06",
                         grepl("pop_07", file, ignore.case = TRUE) ~ "Ltri_pop_07",
                         grepl("pop_08", file, ignore.case = TRUE) ~ "Ltri_pop_08",
                         grepl("pop_10", file, ignore.case = TRUE) ~ "Ltri_pop_10",
                         grepl("pop_11", file, ignore.case = TRUE) ~ "Ltri_pop_11"))

Pi_pops_ltri_df_deg=subset(Pi_pops_ltri_df_deg, select = -c(file))

## Set pop's names for plots
Pi_pops_ltri_df_deg$Pop_names = gsub("Ltri_", "L. tri. - ", Pi_pops_ltri_df_deg$pop)
Pi_pops_ltri_df_deg$Pop_names = gsub("pop_", "pop. ", Pi_pops_ltri_df_deg$Pop_names)

## Remove the NA
Pi_pops_ltri_df_deg = Pi_pops_ltri_df_deg %>% drop_na()

max(Pi_pops_ltri_df_deg$PI) #0.011152

## Boxplot per chrom with each pop 
# Get sep files for each chrom 
Pi_pops_ltri_df_deg_chrom=split(Pi_pops_ltri_df_deg, Pi_pops_ltri_df_deg$CHROM)
length(Pi_pops_ltri_df_deg_chrom)
# Plot function
plot_ltri_Pi_per_chrom=function(x) {
  ggplot(data = x, aes(x = Pop_names, y = PI)) + 
    stat_boxplot(geom ='errorbar', width = 0.3, show.legend = F) +
    geom_boxplot(width = 0.6, outlier.colour="black", outlier.shape=20, outlier.size=1, fill = "#e78ac3") +
    theme_classic()+
    ylim(0,0.015)+
    ggtitle(unique(x$CHROM))+
    ylab(expression(pi))+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4),
      axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1),
      axis.title.x=element_blank(),
      legend.position = "none") 
}
plot_ltri_Pi_chrom = lapply(Pi_pops_ltri_df_deg_chrom, function(x) plot_ltri_Pi_per_chrom(x))
plot_ltri_Pi_chrom_all = ggarrange(
  plotlist = plot_ltri_Pi_chrom,
  ncol = 5,
  nrow = 3,
  labels = "auto")
plot_ltri_Pi_chrom_all



#### L.TENUE ####

## Load the files for Ltenue
setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Window_Pi/Lten_to_Lten/")
file_string_lten="lten_pop_"
file_string_lten_match=sort(list.files(pattern=file_string_lten))
Pi_pops_lten=grep("pi", file_string_lten_match, value=T)
Pi_pops_lten_ls=lapply(Pi_pops_lten, function(x) fread(x, header=T))
Pi_pops_lten_ls=setNames(Pi_pops_lten_ls, Pi_pops_lten)
Pi_pops_lten_df=bind_rows(Pi_pops_lten_ls, .id = "file")

## Add pops information to the df
Pi_pops_lten_df_deg= Pi_pops_lten_df %>%
  mutate(pop = case_when(grepl("pop_06", file) ~ "Lten_pop_06",
                         grepl("pop_08", file, ignore.case = TRUE) ~ "Lten_pop_08",
                         grepl("pop_17", file, ignore.case = TRUE) ~ "Lten_pop_17",
                         grepl("pop_21", file, ignore.case = TRUE) ~ "Lten_pop_21",
                         grepl("pop_23", file, ignore.case = TRUE) ~ "Lten_pop_23",
                         grepl("pop_26", file, ignore.case = TRUE) ~ "Lten_pop_26",
                         grepl("pop_32", file, ignore.case = TRUE) ~ "Lten_pop_32",
                         grepl("pop_34", file, ignore.case = TRUE) ~ "Lten_pop_34"))

Pi_pops_lten_df_deg=subset(Pi_pops_lten_df_deg, select = -c(file))

## Set pop's names for plots
Pi_pops_lten_df_deg$Pop_names = gsub("Lten_", "L. ten. - ", Pi_pops_lten_df_deg$pop)
Pi_pops_lten_df_deg$Pop_names = gsub("pop_", "pop. ", Pi_pops_lten_df_deg$Pop_names)

## Remove the NA
Pi_pops_lten_df_deg = Pi_pops_lten_df_deg %>% drop_na()

max(Pi_pops_lten_df_deg$PI) #0.00555432

## Boxplot per chrom with each pop 
# Get sep files for each chrom 
Pi_pops_lten_df_deg_chrom=split(Pi_pops_lten_df_deg, Pi_pops_lten_df_deg$CHROM)
length(Pi_pops_lten_df_deg_chrom)
# Plot function
plot_lten_Pi_per_chrom=function(x) {
  ggplot(data = x, aes(x = Pop_names, y = PI)) + 
    stat_boxplot(geom ='errorbar', width = 0.3, show.legend = F) +
    geom_boxplot(width = 0.6, outlier.colour="black", outlier.shape=20, outlier.size=1, fill = "#66c2a5") +
    theme_classic()+
    ylim(0,0.015)+
    ggtitle(unique(x$CHROM))+
    ylab(expression(pi))+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4),
      axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1),
      axis.title.x=element_blank(),
      legend.position = "none") 
}
plot_lten_Pi_chrom = lapply(Pi_pops_lten_df_deg_chrom, function(x) plot_lten_Pi_per_chrom(x))
plot_lten_Pi_chrom_all = ggarrange(
  plotlist = plot_lten_Pi_chrom,
  ncol = 5,
  nrow = 2,
  labels = "auto")
plot_lten_Pi_chrom_all


#### DF BOTH SPECIES ####

setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Window_Pi/")

# 1 plot per chrom per spe
plot_Pi_chrom_all = ggarrange(plot_lten_Pi_chrom_all,
                              plot_ltri_Pi_chrom_all,
                              nrow = 2, labels = "auto")
plot_Pi_chrom_all
ggsave(filename = "Plot_Pi_per_chrom.pdf", width = 14, height = 12)

# 1 DF with all pops all spe 
Pi_pops_lten_df_deg ; Pi_pops_ltri_df_deg
Pi_pops = bind_rows(Pi_pops_lten_df_deg, Pi_pops_ltri_df_deg)

Pi_pops_deg= Pi_pops %>%
  mutate(species = case_when(grepl("Lten", pop) ~ "Ltenue",
                             grepl("Ltri", pop, ignore.case = TRUE) ~ "Ltrigynum"))

Pi_pops_deg$Species_names = gsub("Ltenue", "L. tenue", Pi_pops_deg$species)
Pi_pops_deg$Species_names = gsub("Ltrigynum", "L. trigynum", Pi_pops_deg$Species_names)




#### PLOTS BOTH SPECIES ####
# Get sep files for each pop
Pi_pops_deg_pop=split(Pi_pops_deg, Pi_pops_deg$pop)

# Hist per pop with counts for each Pi range
plot_Pi_sites_co=function(x) {
  ggplot(x, aes(PI, fill = CHROM)) +
    geom_histogram(position="identity", alpha=0.4, bins = 200)+
    theme_classic()+
    ylim(0,230)+
    xlab(expression(paste("Mean ", pi)))+
    ggtitle(unique(x$Pop_names))+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4)) 
}

plot_Pi_sites_counts = lapply(Pi_pops_deg_pop, function(x) plot_Pi_sites_co(x))
plot_Pi_sites_counts_all = ggarrange(
  plotlist = plot_Pi_sites_counts,
  ncol = 4,
  nrow = 4,
  labels = "auto",
  common.legend = T)
plot_Pi_sites_counts_all

ggsave(filename = "Plot_Pi_counts.pdf", width = 12, height = 12)


## Boxplot per pop + 1 boxplot per chrom
plot_Pi_per_pops=function(x) {
  ggplot(data = x, aes(x = CHROM, y = PI, fill = CHROM)) + 
    stat_boxplot(geom ='errorbar', width = 0.3, show.legend = F) +
    geom_boxplot(width = 0.6, outlier.colour="black", outlier.shape=20, outlier.size=1) +
    theme_classic()+ 
    ylab(expression(pi))+
    ylim(0,0.015)+
    ggtitle(unique(x$Pop_names))+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4),
      axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1)) 
}

plot_Pi_pops = lapply(Pi_pops_deg_pop, function(x) plot_Pi_per_pops(x))
plot_Pi_pops_all = ggarrange(
  plotlist = plot_Pi_pops,
  ncol = 4,
  nrow = 4,
  labels = "auto",
  common.legend = T)
plot_Pi_pops_all

ggsave(filename = "Plot_Pi_per_pop.pdf", width = 14, height = 12)


## 1 boxplot with all pops and all chroms (1 boxplot / pop) ###
plot_Pi_one = ggplot(data = Pi_pops_deg, aes(x = Pop_names, y = PI, fill = species)) +
  stat_boxplot(geom ='errorbar', width = 0.3, show.legend = F) +
  ylab(expression(paste("Mean ", pi)))+
  geom_boxplot(width = 0.6, outlier.colour="black", outlier.shape=20, outlier.size=1) +
  theme_classic()+
  ylim(0,0.013)+
  scale_fill_manual(values = c("#66c2a5", "#e78ac3"),
                    name = "Species",labels = c("L. tenue", "L. trigynum")) +
  theme(
    axis.line.x = element_line(color = "gray48", size = 0.4),
    axis.line.y = element_line(color = "gray48", size = 0.4),
    axis.text = element_text(size = 15),
    axis.title.x=element_blank(),
    axis.title.y = element_text(size = 17),
    axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1)) 

plot_Pi_one

ggsave(filename = "Plot_Pi.pdf", width = 10, height = 8)


#### Stats per pop ####

summ_avg_Pi = function(x) {
  y = x %>%
    group_by(pop) %>%
    summarize(
      Mean = mean(PI, na.rm = T),
      Median = median(PI, na.rm = T),
      sd = sd(PI, na.rm = T),
      q1 = quantile(PI, 0.25, na.rm = T),
      q2 = quantile(PI, 0.50, na.rm = T),
      q3 = quantile(PI, 0.75, na.rm = T)
    )
  return(y)
}

summ_avg_Pi_pops=lapply(Pi_pops_deg_pop, function(x) summ_avg_Pi(x))

Pi_avg_pops=bind_rows(summ_avg_Pi_pops, .id = "pop")

kable(Pi_avg_pops, digits=4, caption="Table 1. PI estimates for all sites, all populations") %>%
  kable_classic(full_width = T, html_font = "Helvetica")

write.table(Pi_avg_pops, file = "PI_summ.txt", col.names = T, row.names = F, quote = F, sep ="\t")


## Test for differences in medians & means betw Lten and Ltryg pops
Pi_avg_pops$spe = gsub("_pop[^ ]*","",Pi_avg_pops$pop)

Lten_vs_Ltri_mean_Pi <- wilcox.test(Mean ~ spe, data = Pi_avg_pops, exact = F) ; Lten_vs_Ltri_mean_Pi
# W = 64, p-value = 0.0009391
Lten_vs_Ltri_median_Pi <- wilcox.test(Median ~ spe, data = Pi_avg_pops, exact = F) ; Lten_vs_Ltri_median_Pi
# W = 64, p-value = 0.0009391

group_by(Pi_avg_pops, spe) %>%
  summarise(
    count = n(),
    mean = mean(Mean, na.rm = TRUE),
    IQR = IQR(Mean, na.rm = TRUE)
  )

signif <- grobTree(textGrob("***", x=0.48,  y=0.97, hjust=0, gp=gpar(col="gray48", fontsize=10, fontface="bold")))

plot_Lten_vs_Ltri_median = ggplot(Pi_avg_pops, aes(x = spe, y = Median, fill = spe)) +
  geom_boxplot(color = "gray48", outlier.shape = NA,alpha = 1, width=0.1) +
  theme_classic() + 
  theme(text = element_text(size = 12)) +
  theme(axis.line.x = element_line(color = "gray48", size = 0.4),
        axis.line.y = element_line(color = "gray48", size = 0.4),
        axis.text.x=element_blank()) +
  ylab(expression(paste("Median ", pi)))+ 
  xlab("Species") +
  scale_fill_manual(values = c("#66c2a5", "#e78ac3"),
                    name = "Species",labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(values = c("#66c2a5", "#e78ac3"))+
  geom_segment(aes(x = 1, y = 0.0018, xend = 2, yend = 0.0018), size = 0.3, colour = "gray48") + 
  annotation_custom(signif)
plot_Lten_vs_Ltri_median
ggsave(filename = "Plot_median_Lten_vs_Ltri.pdf",width = 6, height = 6)

plot_Lten_vs_Ltri_mean = ggplot(Pi_avg_pops, aes(x = spe, y = Mean, fill = spe)) +
  geom_boxplot(color = "gray48",outlier.shape = NA,alpha = 1, width=0.1) +
  theme_classic() + 
  theme(text = element_text(size = 12)) +
  theme(axis.line.x = element_line(color = "gray48", size = 0.4),
        axis.line.y = element_line(color = "gray48", size = 0.4),
        axis.text.x=element_blank()) +
  ylab(expression(paste("Mean ", pi)))+ 
  xlab("Species") +
  scale_fill_manual(values = c("#66c2a5", "#e78ac3"),
                    name = "Species",labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(values = c("#66c2a5", "#e78ac3"))+
  geom_segment(aes(x = 1, y = 0.0018, xend = 2, yend = 0.0018), size = 0.3, colour = "gray48") + 
  annotation_custom(signif)
ggsave(filename = "Plot_mean_Lten_vs_Ltri.pdf", width = 6, height = 6)


### Test between populations 

Kruskal_mean_Pi = kruskal.test(Mean ~ pop, data = Pi_avg_pops)
#Kruskal-Wallis chi-squared = 15, df = 15, p-value = 0.4514
Kruskal_median_Pi = kruskal.test(Median ~ pop, data = Pi_avg_pops)
#Kruskal-Wallis chi-squared = 15, df = 15, p-value = 0.4514

# Perform Dunn's Test with Bonferroni correction for p-values

dunn_Pi_mean = dunnTest(Mean ~ pop,
                        data = Pi_avg_pops,
                        method = "bh")

dunn_Pi_median = dunnTest(Median ~ pop,
                          data = Pi_avg_pops,
                          method = "bh")

write.table(dunn_Pi_median$res, file = "Pi_dunn_test_median.txt", col.names = T, row.names = F, quote = F, sep ="\t")
write.table(dunn_Pi_mean$res, file = "Pi_dunn_test_mean.txt", col.names = T, row.names = F, quote = F, sep ="\t")


