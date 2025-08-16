require("gtools")
require("tidyverse")

# List files with sample information
pop_files = sort(list.files(pattern = "lten_ltri_pops_"))

# Create permutations between elements in vector
pop_files_comb = permutations(n = length(pop_files), r = 2, v = pop_files)

# Split df into list per row
pop_files_comb_ls = split(pop_files_comb, 1:nrow(pop_files_comb))

# Sort to identify rows with the same sample name
pop_files_comb_ls_sort = lapply(pop_files_comb_ls, function(x) sort(x))

pop_files_comb_df_sort = as.data.frame(do.call(rbind, pop_files_comb_ls_sort))

# Deduplicate df
pop_files_comb_df_sort_dedup = pop_files_comb_df_sort %>% distinct()

write.table(pop_files_comb_df_sort_dedup, "lten_ltri_pops_diff_permutations.txt", col.names = F, row.names = F, quote = F)
