python3 dadi_simple.py \
  --populations ${1} \
  --input-prefix . \
  --input-suffix .sfs \
  --models ${2} \
  \
  --p0-vic_nomig      2 0.5 0.1 0.4 \
  --lower-vic_nomig   0.01 0.01 0 0.2 \
  --upper-vic_nomig   50 0.6 0.5 0.8 \
  \
  --p0-split_growth      2 1 2 0.1 0.4 \
  --lower-split_growth   0.01 0.01 0.01 0 0.2 \
  --upper-split_growth   50   50   50   0.5 0.8 \
  \
  --p0-split_growth_S    0.85 2.75e-02 1.3e-02 1.056e-01 0.001 2.0e-01\
  --lower-split_growth_S 0   0.001 0.001 0.01 0.0001 0.1 \
  --upper-split_growth_S 1   2   2   2   0.3 0.7 \
  \
  --p0-split_growth_S_set 2.75933317e-02 1.30102085e-02 1.05696307e-01 0.001 2.0e-01 \
  --lower-split_growth_S_set 0.01 0.01 0.01 0.0001 0.2 \
  --upper-split_growth_S_set 5   5   5   0.5 0.8 \
  \
  --p0-split_no_growth   2 1 2 0.1 0.4 \
  --lower-split_no_growth 0.01 0.01 0.01 0 0.2 \
  --upper-split_no_growth 50   50   50   0.5 0.8 \
  \
  --p0-split_two_epoch   1 1 2 2 0.1 0.4 1 1 \
  --lower-split_two_epoch 0.01 0.01 0.01 0.01 0 0.2 0.01 0.01 \
  --upper-split_two_epoch 50   50   50   50   0.5 0.8 20   20 \
  \
  --p0-no_mig_size       0.95046174 1.5789427  0.11180654 0.02499491 0.58698118 0.06045902 0.001 2.0e-01 \
  --lower-no_mig_size    0.1 0.1 0.001 0.001 0.1 0.01 0.0001 0.2 \
  --upper-no_mig_size    3   3   2   2   2   1   0.3 0.7 \
  \
  --p0-founder_nomig     1 2 0.5 0.1 0.4 \
  --lower-founder_nomig  0.01 0.01 0.01 0 0.2 \
  --upper-founder_nomig  50   50   1    0.5 0.8 \
  \
  --nreps 100 \
  --maxiter 500
