#!/usr/bin/bash
# Get from .model files:

for i in nofilter_miss0_maf005_9l.model; do
grep DOM ${i} | tr ":" " " | sort -k9,9g -k1,1 -k3,3g | awk '{print$4,$7,$8,$5}' >mod_frq
head -n 1 ${i} | awk '{print$3,$6,$7,$4}' > hd_mod
cat hd_mod mod_frq > tmp && mv tmp mod_frq
paste -d " " ${i}.dom.fisher.adjusted mod_frq > ${i}_FRQ.dom.fisher.adjusted
awk 'NR==1 {print $0, "Expected_GT"; next} $11=="13/0" && $12=="0/8" {print $0, "1"; next} {print $0, "0"}' ${i}_FRQ.dom.fisher.adjusted > tmp && mv tmp ${i}_FRQ.dom.fisher.adjusted
done

awk '$8<0.05 {print$1}' nofilter_ALLinds_miss0_maf005_50kb_0.2.model_FRQ.dom.fisher.adjusted | sort | uniq -c
awk '$8<0.05 && $14==1 {print$1}' nofilter_ALLinds_miss0_maf005_50kb_0.2.model_FRQ.dom.fisher.adjusted | sort | uniq -c


#for j in dom gen rec; do
#paste -d " " ${i}.${j}.fisher.adjusted mod_frq > ${i}_FRQ.${j}.fisher.adjusted
#done
#done


# Or similarly for the .assoc.fisher files

for i in nofilter_miss0_maf005.assoc.fisher nofilter_miss0_maf005_pruned_100kb_01.assoc.fisher; do
sort -k8,8g -k1,1 -k3,3g ${i} | awk '{print$4,$5,$6,$7}' > ${i}_freq.txt
paste -d " " ${i}.adjusted ${i}_freq.txt > ${i}_FRQ.adjusted
awk 'NR==1 {print $0, "Expected_frq"; next} $12>0.4 && $12<0.6 && ($13<0.1 || $13 >0.9) {print $0, "1"; next} {print $0, "0"}' ${i}_FRQ.adjusted > tmp && mv tmp ${i}_FRQ.adjusted
done

#check BH on 0.05
awk '$9<0.05 {print$1}' nofilter_miss0_maf005_pruned_100kb_01.assoc.fisher_FRQ.adjusted | sort | uniq -c
awk '$9<0.05 && $15==1 {print$1}' nofilter_miss0_maf005_pruned_100kb_01.assoc.fisher_FRQ.adjusted | sort | uniq -c
