# List of rrquired libraries
library("data.table") ; library("stringr");library("ggplot2");library("tidyverse")
library("dplyr");library("qqman");library("readr");library("ggrepel");library("RColorBrewer");library("kableExtra")
library("ggpubr");library("FSA");library("IRanges");library("ggpubr");library("ggsignif");library("grid")
library("gridExtra")


#### L.TRIGYNUM ####

## Load the files for Ltrig 
setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Selection/Tajima_D/Sep_vcf/Ltri_to_Ltri/All_pos/")
file_string_ltri="pop_"
file_string_ltri_match=sort(list.files(pattern=file_string_ltri))
TajimaD_pops_ltri=grep("Tajima", file_string_ltri_match, value=T)
TajimaD_pops_ltri_ls=lapply(TajimaD_pops_ltri, function(x) fread(x, header=T))
TajimaD_pops_ltri_ls=setNames(TajimaD_pops_ltri_ls, TajimaD_pops_ltri)
TajimaD_pops_ltri_df=bind_rows(TajimaD_pops_ltri_ls, .id = "file")

## Add pops information to the df
TajimaD_pops_ltri_df_deg= TajimaD_pops_ltri_df %>%
  mutate(pop = case_when(grepl("pop_01", file) ~ "Ltri_pop_01",
                         grepl("pop_03", file, ignore.case = TRUE) ~ "Ltri_pop_03",
                         grepl("pop_04", file, ignore.case = TRUE) ~ "Ltri_pop_04",
                         grepl("pop_06", file, ignore.case = TRUE) ~ "Ltri_pop_06",
                         grepl("pop_07", file, ignore.case = TRUE) ~ "Ltri_pop_07",
                         grepl("pop_08", file, ignore.case = TRUE) ~ "Ltri_pop_08",
                         grepl("pop_10", file, ignore.case = TRUE) ~ "Ltri_pop_10",
                         grepl("pop_11", file, ignore.case = TRUE) ~ "Ltri_pop_11"))

TajimaD_pops_ltri_df_deg=subset(TajimaD_pops_ltri_df_deg, select = -c(file))

## Set pop's names for plots
TajimaD_pops_ltri_df_deg$Pop_names = gsub("Ltri_", "L. tri. - ", TajimaD_pops_ltri_df_deg$pop)
TajimaD_pops_ltri_df_deg$Pop_names = gsub("pop_", "pop. ", TajimaD_pops_ltri_df_deg$Pop_names)

## Remove the NA
TajimaD_pops_ltri_df_deg = TajimaD_pops_ltri_df_deg %>% drop_na()

max(TajimaD_pops_ltri_df_deg$TajimaD) #3.95883




#### L.TENUE ####

## Load the files for Ltenue
setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Selection/Tajima_D/Sep_vcf/Lten_to_Lten/All_pos/")
file_string_lten="pop_"
file_string_lten_match=sort(list.files(pattern=file_string_lten))
TajimaD_pops_lten=grep("TajimaD", file_string_lten_match, value=T)
TajimaD_pops_lten_ls=lapply(TajimaD_pops_lten, function(x) fread(x, header=T))
TajimaD_pops_lten_ls=setNames(TajimaD_pops_lten_ls, TajimaD_pops_lten)
TajimaD_pops_lten_df=bind_rows(TajimaD_pops_lten_ls, .id = "file")

## Add pops information to the df
TajimaD_pops_lten_df_deg= TajimaD_pops_lten_df %>%
  mutate(pop = case_when(grepl("pop_06", file) ~ "Lten_pop_06",
                         grepl("pop_08", file, ignore.case = TRUE) ~ "Lten_pop_08",
                         grepl("pop_17", file, ignore.case = TRUE) ~ "Lten_pop_17",
                         grepl("pop_21", file, ignore.case = TRUE) ~ "Lten_pop_21",
                         grepl("pop_23", file, ignore.case = TRUE) ~ "Lten_pop_23",
                         grepl("pop_26", file, ignore.case = TRUE) ~ "Lten_pop_26",
                         grepl("pop_32", file, ignore.case = TRUE) ~ "Lten_pop_32",
                         grepl("pop_34", file, ignore.case = TRUE) ~ "Lten_pop_34"))

TajimaD_pops_lten_df_deg=subset(TajimaD_pops_lten_df_deg, select = -c(file))

## Set pop's names for plots
TajimaD_pops_lten_df_deg$Pop_names = gsub("Lten_", "L. ten. - ", TajimaD_pops_lten_df_deg$pop)
TajimaD_pops_lten_df_deg$Pop_names = gsub("pop_", "pop. ", TajimaD_pops_lten_df_deg$Pop_names)

## Remove the NA
TajimaD_pops_lten_df_deg = TajimaD_pops_lten_df_deg %>% drop_na()

max(TajimaD_pops_lten_df_deg$TajimaD) #3.09471




#### PLOTS BOTH SPECIES ####

setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Selection/Tajima_D/Sep_vcf/")

TajimaD_pops_lten_df_deg ; TajimaD_pops_ltri_df_deg
TajimaD_pops = bind_rows(TajimaD_pops_lten_df_deg, TajimaD_pops_ltri_df_deg)

TajimaD_pops_deg= TajimaD_pops %>%
  mutate(species = case_when(grepl("Lten", pop) ~ "Ltenue",
                             grepl("Ltri", pop, ignore.case = TRUE) ~ "Ltrigynum"))

TajimaD_pops_deg$Species_names = gsub("Ltenue", "L. tenue", TajimaD_pops_deg$species)
TajimaD_pops_deg$Species_names = gsub("Ltrigynum", "L. trigynum", TajimaD_pops_deg$Species_names)


# Get sep files for each pop
TajimaD_pops_deg_pop=split(TajimaD_pops_deg, TajimaD_pops_deg$pop)

# Hist per pop with counts for each TajimaD range
plot_TD_sites_co=function(x) {
  ggplot(x, aes(TajimaD, fill = CHROM)) +
    geom_histogram(position="identity", alpha=0.4, bins = 200)+
    theme_classic()+
    ylim(0,45)+
    xlab(expression(paste("Tajima D")))+
    ggtitle(unique(x$Pop_names))+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4)) 
}

plot_TD_sites_counts = lapply(TajimaD_pops_deg_pop, function(x) plot_TD_sites_co(x))
plot_TD_sites_counts_all = ggarrange(
  plotlist = plot_TD_sites_counts,
  ncol = 4,
  nrow = 4,
  labels = "auto",
  common.legend = T)
plot_TD_sites_counts_all

ggsave(filename = "Plot_TD_counts.pdf", width = 12, height = 12)

## Boxplot per pop + 1 boxplot per chrom
plot_TD_per_pops=function(x) {
  ggplot(data = x, aes(x = CHROM, y = TajimaD, fill = CHROM)) + 
    stat_boxplot(geom ='errorbar', width = 0.3, show.legend = F) +
    geom_boxplot(width = 0.6, outlier.colour="black", outlier.shape=20, outlier.size=1) +
    theme_classic()+ 
    ylab("Tajima's D")+
    ylim(-3,4)+
    ggtitle(unique(x$Pop_names))+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4)) 
}

plot_TD_pops = lapply(TajimaD_pops_deg_pop, function(x) plot_TD_per_pops(x))
plot_TD_pops_all = ggarrange(
  plotlist = plot_TD_pops,
  ncol = 4,
  nrow = 4,
  labels = "auto",
  common.legend = T)
plot_TD_pops_all

ggsave(filename = "Plot_TD_per_pop.pdf", width = 14, height = 12)


## Get sep files for each chrom 
TajimaD_pops_deg_chrom=split(TajimaD_pops_deg, TajimaD_pops_deg$CHROM)
length(TajimaD_pops_deg_chrom)

# Boxplot per chrom with each pop 
plot_TD_per_chrom=function(x) {
  ggplot(data = x, aes(x = Pop_names, y = TajimaD, fill = species)) + 
    stat_boxplot(geom ='errorbar', width = 0.3, show.legend = F) +
    geom_boxplot(width = 0.6, outlier.colour="black", outlier.shape=20, outlier.size=1) +
    theme_classic()+
    ylim(-3,4)+
    ggtitle(unique(x$CHROM))+
    #scale_fill_manual(values = c("#e78ac3", "#66c2a5"),
    #                  name = "Species",labels = c("L. trigynum", "L. tenue")) +
    ylab("Tajima's D")+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4),
      axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1),
      axis.title.x=element_blank(),
      legend.position = "none") 
}

plot_TD_chrom = lapply(TajimaD_pops_deg_chrom, function(x) plot_TD_per_chrom(x))
plot_TD_chrom_all = ggarrange(
  plotlist = plot_TD_chrom,
  ncol = 6,
  nrow = 4,
  labels = "auto")
plot_TD_chrom_all

ggsave(filename = "Plot_TD_per_chrom.pdf", width = 14, height = 12)


## 1 boxplot with all pops and all chroms (1 boxplot / pop) ###
plot_TD_one = ggplot(data = TajimaD_pops_deg, aes(x = Pop_names, y = TajimaD, fill = species)) +
  stat_boxplot(geom ='errorbar', width = 0.3, show.legend = F) +
  ylab("Tajima's D")+
  geom_boxplot(width = 0.6, outlier.colour="black", outlier.shape=20, outlier.size=1) +
  theme_classic()+ylim(-3,4)+
  scale_fill_manual(values = c("#66c2a5", "#e78ac3"),
                    name = "Species",labels = c("L. tenue", "L. trigynum")) +
  theme(
    axis.line.x = element_line(color = "gray48", size = 0.4),
    axis.line.y = element_line(color = "gray48", size = 0.4),
    axis.text = element_text(size = 15),
    axis.title.x=element_blank(),
    axis.title.y = element_text(size = 17),
    axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1)) 

plot_TD_one

ggsave(filename = "Plot_TD.pdf", width = 10, height = 8)






#### Stats per pop ####

summ_avg_TD = function(x) {
  y = x %>%
    group_by(pop) %>%
    summarize(
      Mean = mean(TajimaD, na.rm = T),
      Median = median(TajimaD, na.rm = T),
      sd = sd(TajimaD, na.rm = T),
      q1 = quantile(TajimaD, 0.25, na.rm = T),
      q2 = quantile(TajimaD, 0.50, na.rm = T),
      q3 = quantile(TajimaD, 0.75, na.rm = T)
    )
  return(y)
}

summ_avg_TD_pops=lapply(TajimaD_pops_deg_pop, function(x) summ_avg_TD(x))

TD_avg_pops=bind_rows(summ_avg_TD_pops, .id = "pop")

kable(TD_avg_pops, digits=4, caption="Table 1. Tajima's D estimates for all sites, all populations") %>%
  kable_classic(full_width = T, html_font = "Helvetica")

write.table(TD_avg_pops, file = "TD_summ.txt", col.names = T, row.names = F, quote = F, sep ="\t")


## Test for differences in medians & means betw Lten and Ltryg pops
TD_avg_pops$spe = gsub("_pop[^ ]*","",TD_avg_pops$pop)

Lten_vs_Ltri_mean_TD <- wilcox.test(Mean ~ spe, data = TD_avg_pops, exact = F) ; Lten_vs_Ltri_mean_TD
#W = 9, p-value = 0.01813
Lten_vs_Ltri_median_TD <- wilcox.test(Median ~ spe, data = TD_avg_pops, exact = F) ; Lten_vs_Ltri_median_TD
#W = 31, p-value = 0.9581

group_by(TD_avg_pops, spe) %>%
  summarise(
    count = n(),
    mean = mean(Mean, na.rm = TRUE),
    IQR = IQR(Mean, na.rm = TRUE)
  )

signif <- grobTree(textGrob("**", x=0.48,  y=0.97, hjust=0, gp=gpar(col="gray48", fontsize=10, fontface="bold")))

plot_Lten_vs_Ltri_median = ggplot(TD_avg_pops, aes(x = spe, y = Median, fill = spe)) +
  geom_boxplot(color = "gray48",outlier.shape = NA,alpha = 1, width=0.1) +
  theme_classic() + 
  ylim(-0.6,0.6) +
  theme(text = element_text(size = 12)) +
  theme(axis.line.x = element_line(color = "gray48", size = 0.4),
        axis.line.y = element_line(color = "gray48", size = 0.4)) +
  ylab("Tajima's D - median")+ 
  xlab("Species") +
  theme(axis.text.x = element_text(angle = 90))+
  scale_fill_manual(values = c("#66c2a5", "#e78ac3"),
                    name = "Species",labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(values = c("#66c2a5", "#e78ac3"))+
  theme(axis.text.x=element_blank()) 
ggsave(filename = "Plot_median_Lten_vs_Ltri.pdf",width = 6, height = 6)

plot_Lten_vs_Ltri_mean = ggplot(TD_avg_pops, aes(x = spe, y = Mean, fill = spe)) +
  geom_boxplot(color = "gray48",outlier.shape = NA,alpha = 1, width=0.1) +
  theme_classic() + 
  ylim(-0.6,0.6) +
  theme(text = element_text(size = 12)) +
  theme(axis.line.x = element_line(color = "gray48", size = 0.4),
        axis.line.y = element_line(color = "gray48", size = 0.4)) +
  ylab("Tajima's D - mean")+ xlab("Species") +
  theme(axis.text.x = element_text(angle = 90))+
  scale_fill_manual(values = c("#66c2a5", "#e78ac3"),
                    name = "Species",labels = c("L. tenue", "L. trigynum"))+
  scale_color_manual(values = c("#66c2a5", "#e78ac3"))+
  theme(axis.text.x=element_blank()) +
  geom_segment(aes(x = 1, y = 0.6, xend = 2, yend = 0.6), size = 0.3, colour = "gray48") + 
  annotation_custom(signif)
ggsave(filename = "Plot_mean_Lten_vs_Ltri.pdf", width = 6, height = 6)


### Test between populations 

Kruskal_mean = kruskal.test(Mean ~ pop, data = TD_avg_pops)
#Kruskal-Wallis chi-squared = 15, df = 15, p-value = 0.4514
Kruskal_median = kruskal.test(Median ~ pop, data = TD_avg_pops)
#Kruskal-Wallis chi-squared = 15, df = 15, p-value = 0.4514

# Perform Dunn's Test with Bonferroni correction for p-values

dunn_TD_mean = dunnTest(Mean ~ pop,
                        data = TD_avg_pops,
                        method = "bh")

dunn_TD_median = dunnTest(Median ~ pop,
                          data = TD_avg_pops,
                          method = "bh")

write.table(dunn_TD_median$res, file = "TD_dunn_test_median.txt", col.names = T, row.names = F, quote = F, sep ="\t")
write.table(dunn_TD_mean$res, file = "TD_dunn_test_mean.txt", col.names = T, row.names = F, quote = F, sep ="\t")


# ==============================================================================================================
#### FOR 0 AND 4 FOLD SITES 
# ==============================================================================================================


#### L.TRIGYNUM ####

## Load the files for Ltrig 
setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Selection/Tajima_D/Sep_vcf/Ltri_to_Ltri/04fold/")
file_string_ltri="pop_"
file_string_ltri_match=sort(list.files(pattern=file_string_ltri))
TajimaD_pops_ltri=grep("Tajima", file_string_ltri_match, value=T)
TajimaD_pops_ltri_ls=lapply(TajimaD_pops_ltri, function(x) fread(x, header=T))
TajimaD_pops_ltri_ls=setNames(TajimaD_pops_ltri_ls, TajimaD_pops_ltri)
TajimaD_pops_ltri_df=bind_rows(TajimaD_pops_ltri_ls, .id = "file")

## Add pops information to the df
TajimaD_pops_ltri_df_deg= TajimaD_pops_ltri_df %>%
  mutate(pop = case_when(grepl("pop_01", file) ~ "Ltri_pop_01",
                         grepl("pop_03", file, ignore.case = TRUE) ~ "Ltri_pop_03",
                         grepl("pop_04", file, ignore.case = TRUE) ~ "Ltri_pop_04",
                         grepl("pop_06", file, ignore.case = TRUE) ~ "Ltri_pop_06",
                         grepl("pop_07", file, ignore.case = TRUE) ~ "Ltri_pop_07",
                         grepl("pop_08", file, ignore.case = TRUE) ~ "Ltri_pop_08",
                         grepl("pop_10", file, ignore.case = TRUE) ~ "Ltri_pop_10",
                         grepl("pop_11", file, ignore.case = TRUE) ~ "Ltri_pop_11"),
         site = case_when(grepl("0fold", file) ~ "0fold",
                          grepl("4fold", file) ~ "4fold"))

TajimaD_pops_ltri_df_deg=subset(TajimaD_pops_ltri_df_deg, select = -c(file))

## Set pop's names for plots
TajimaD_pops_ltri_df_deg$Pop_names = gsub("Ltri_", "L. tri. - ", TajimaD_pops_ltri_df_deg$pop)
TajimaD_pops_ltri_df_deg$Pop_names = gsub("pop_", "pop. ", TajimaD_pops_ltri_df_deg$Pop_names)

## Remove the NA
TajimaD_pops_ltri_df_deg = TajimaD_pops_ltri_df_deg %>% drop_na()

TajimaD_pops_ltri_site_df_deg = split(TajimaD_pops_ltri_df_deg, TajimaD_pops_ltri_df_deg$site)
max(TajimaD_pops_ltri_site_df_deg$`0fold`$TajimaD) #3.7783
max(TajimaD_pops_ltri_site_df_deg$`4fold`$TajimaD) #3.70823



#### L.TENUE ####

## Load the files for Ltenue
setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Selection/Tajima_D/Sep_vcf/Lten_to_Lten/04fold/")
file_string_lten="pop_"
file_string_lten_match=sort(list.files(pattern=file_string_lten))
TajimaD_pops_lten=grep("TajimaD", file_string_lten_match, value=T)
TajimaD_pops_lten_ls=lapply(TajimaD_pops_lten, function(x) fread(x, header=T))
TajimaD_pops_lten_ls=setNames(TajimaD_pops_lten_ls, TajimaD_pops_lten)
TajimaD_pops_lten_df=bind_rows(TajimaD_pops_lten_ls, .id = "file")

## Add pops information to the df
TajimaD_pops_lten_df_deg= TajimaD_pops_lten_df %>%
  mutate(pop = case_when(grepl("pop_06", file) ~ "Lten_pop_06",
                         grepl("pop_08", file, ignore.case = TRUE) ~ "Lten_pop_08",
                         grepl("pop_17", file, ignore.case = TRUE) ~ "Lten_pop_17",
                         grepl("pop_21", file, ignore.case = TRUE) ~ "Lten_pop_21",
                         grepl("pop_23", file, ignore.case = TRUE) ~ "Lten_pop_23",
                         grepl("pop_26", file, ignore.case = TRUE) ~ "Lten_pop_26",
                         grepl("pop_32", file, ignore.case = TRUE) ~ "Lten_pop_32",
                         grepl("pop_34", file, ignore.case = TRUE) ~ "Lten_pop_34"),
         site = case_when(grepl("0fold", file) ~ "0fold",
                          grepl("4fold", file) ~ "4fold"))

TajimaD_pops_lten_df_deg=subset(TajimaD_pops_lten_df_deg, select = -c(file))

## Set pop's names for plots
TajimaD_pops_lten_df_deg$Pop_names = gsub("Lten_", "L. ten. - ", TajimaD_pops_lten_df_deg$pop)
TajimaD_pops_lten_df_deg$Pop_names = gsub("pop_", "pop. ", TajimaD_pops_lten_df_deg$Pop_names)

## Remove the NA
TajimaD_pops_lten_df_deg = TajimaD_pops_lten_df_deg %>% drop_na()

TajimaD_pops_lten_sites_df_deg = split(TajimaD_pops_lten_df_deg, TajimaD_pops_lten_df_deg$site)
max(TajimaD_pops_lten_sites_df_deg$`0fold`$TajimaD) #3.59806
max(TajimaD_pops_lten_sites_df_deg$`4fold`$TajimaD) #3.21208




#### PLOTS BOTH SPECIES ####

setwd("~/Dropbox (Personal)/Supergenes/Project_2_Ltry_paper/Selection/Tajima_D/Sep_vcf/")

TajimaD_pops_lten_df_deg ; TajimaD_pops_ltri_df_deg
TajimaD_pops = bind_rows(TajimaD_pops_lten_df_deg, TajimaD_pops_ltri_df_deg)

TajimaD_pops_deg= TajimaD_pops %>%
  mutate(species = case_when(grepl("Lten", pop) ~ "Ltenue",
                             grepl("Ltri", pop, ignore.case = TRUE) ~ "Ltrigynum"))

TajimaD_pops_deg$Species_names = gsub("Ltenue", "L. tenue", TajimaD_pops_deg$species)
TajimaD_pops_deg$Species_names = gsub("Ltrigynum", "L. trigynum", TajimaD_pops_deg$Species_names)


# Get sep files for each pop
TajimaD_pops_deg_pop=split(TajimaD_pops_deg, TajimaD_pops_deg$pop)

# Hist per pop with counts for each TajimaD range
plot_TD_sites_co=function(x) {
  ggplot(x, aes(TajimaD, fill = site)) +
    geom_histogram(position="identity", alpha=0.4, bins = 200)+
    theme_classic()+
    scale_fill_manual(values=c("#b2182b", "#2166ac"))+
    ylim(0,45)+
    xlab(expression(paste("Tajima D")))+
    ggtitle(unique(x$Pop_names))+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4)) 
}

plot_TD_sites_counts = lapply(TajimaD_pops_deg_pop, function(x) plot_TD_sites_co(x))
plot_TD_sites_counts_all = ggarrange(
  plotlist = plot_TD_sites_counts,
  ncol = 4,
  nrow = 4,
  labels = "auto",
  common.legend = T)
plot_TD_sites_counts_all

ggsave(filename = "Plot_TD_counts_04fold.pdf", width = 12, height = 12)

## Boxplot per pop + 1 boxplot per chrom
plot_TD_per_pops=function(x) {
  ggplot(data = x, aes(x = CHROM, y = TajimaD, fill = site)) + 
    stat_boxplot(geom ='errorbar', width = 0.3, show.legend = F) +
    geom_boxplot(width = 0.6, outlier.colour="black", outlier.shape=20, outlier.size=1) +
    theme_classic()+ 
    scale_fill_manual(values=c("#b2182b", "#2166ac"))+
    ylab("Tajima's D")+
    ylim(-3,4)+
    ggtitle(unique(x$Pop_names))+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4),
      axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1)) 
}

plot_TD_pops = lapply(TajimaD_pops_deg_pop, function(x) plot_TD_per_pops(x))
plot_TD_pops_all = ggarrange(
  plotlist = plot_TD_pops,
  ncol = 4,
  nrow = 4,
  labels = "auto",
  common.legend = T)
plot_TD_pops_all

ggsave(filename = "Plot_TD_per_pop_04fold.pdf", width = 14, height = 12)


## Get sep files for each chrom 
TajimaD_pops_deg_chrom=split(TajimaD_pops_deg, TajimaD_pops_deg$CHROM)
length(TajimaD_pops_deg_chrom)

# Boxplot per chrom with each pop 
plot_TD_per_chrom=function(x) {
  ggplot(data = x, aes(x = Pop_names, y = TajimaD, fill = site)) + 
    stat_boxplot(geom ='errorbar', width = 0.3, show.legend = F) +
    geom_boxplot(width = 0.6, outlier.colour="black", outlier.shape=20, outlier.size=1) +
    theme_classic()+
    scale_fill_manual(values=c("#b2182b", "#2166ac"))+
    ylim(-3,4)+
    ggtitle(unique(x$CHROM))+
    ylab("Tajima's D")+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4),
      axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1),
      axis.title.x=element_blank(),
      legend.position = "none") 
}

plot_TD_chrom = lapply(TajimaD_pops_deg_chrom, function(x) plot_TD_per_chrom(x))
plot_TD_chrom_all = ggarrange(
  plotlist = plot_TD_chrom,
  ncol = 6,
  nrow = 4,
  labels = "auto")
plot_TD_chrom_all

ggsave(filename = "Plot_TD_per_chrom_04fold.pdf", width = 14, height = 12)


## 1 boxplot with all pops and all chroms (1 boxplot / pop) ###
TajimaD_pops_deg_site=split(TajimaD_pops_deg, TajimaD_pops_deg$site)

plot_TD_one = function(x) {
  ggplot(data = x, aes(x = Pop_names, y = TajimaD, fill = species)) +
    stat_boxplot(geom ='errorbar', width = 0.3, show.legend = F) +
    ylab("Tajima's D")+
    ggtitle(unique(x$site))+
    geom_boxplot(width = 0.6, outlier.colour="black", outlier.shape=20, outlier.size=1) +
    theme_classic()+ylim(-3,4)+
    scale_fill_manual(values = c("#66c2a5", "#e78ac3"),
                      name = "Species",labels = c("L. tenue", "L. trigynum")) +
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4),
      axis.text = element_text(size = 15),
      axis.title.x=element_blank(),
      axis.title.y = element_text(size = 17),
      axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1)) 
}

plot_TD_04fold = lapply(TajimaD_pops_deg_site, function(x) plot_TD_one(x))
plot_TD_04fold_all = ggarrange(
  plotlist = plot_TD_04fold,
  ncol = 1,
  nrow = 2,
  labels = "auto",
  common.legend = T)
plot_TD_04fold_all

ggsave(filename = "Plot_TD_04fold.pdf", width = 10, height = 8)

## 1 boxplot with all pops and all chroms (1 boxplot / pop) ###
TajimaD_pops_deg_spe=split(TajimaD_pops_deg, TajimaD_pops_deg$species)

plot_TD_one_spe = function(x) {
  ggplot(data = x, aes(x = Pop_names, y = TajimaD, fill = site)) +
    stat_boxplot(geom ='errorbar', width = 0.3, show.legend = F) +
    ylab("Tajima's D")+
    ggtitle(unique(x$Species_names))+
    geom_boxplot(width = 0.6, outlier.colour="black", outlier.shape=20, outlier.size=1) +
    theme_classic()+ylim(-3,4)+
    scale_fill_manual(values=c("#b2182b", "#2166ac"))+
    theme(
      axis.line.x = element_line(color = "gray48", size = 0.4),
      axis.line.y = element_line(color = "gray48", size = 0.4),
      axis.text = element_text(size = 15),
      axis.title.x=element_blank(),
      axis.title.y = element_text(size = 17),
      axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1)) 
}

plot_TD_04fold_spe = lapply(TajimaD_pops_deg_spe, function(x) plot_TD_one_spe(x))
plot_TD_04fold_spe_all = ggarrange(
  plotlist = plot_TD_04fold_spe,
  ncol = 1,
  nrow = 2,
  labels = "auto",
  common.legend = T)
plot_TD_04fold_spe_all

ggsave(filename = "Plot_TD_04fold_spe.pdf", width = 10, height = 8)


