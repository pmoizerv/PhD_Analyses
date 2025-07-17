#!/usr/bin/env bash

# Usage:
# ./run_all_1d.sh --sfs AA176-32.sfs AA-Mad-18.sfs --models two three neutral bottle

# -------------------------
# Parse args
# -------------------------
MODELS_TO_RUN=()
SFS_FILES=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --sfs)
      shift
      while [[ $# -gt 0 && "$1" != --* ]]; do
        SFS_FILES+=("$1")
        shift
      done
      ;;
    --models)
      shift
      while [[ $# -gt 0 && "$1" != --* ]]; do
        MODELS_TO_RUN+=("$1")
        shift
      done
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

if [ ${#SFS_FILES[@]} -eq 0 ] || [ ${#MODELS_TO_RUN[@]} -eq 0 ]; then
  echo "Usage: $0 --sfs file1.sfs file2.sfs ... --models two three bottle neutral"
  exit 1
fi

# -------------------------
# Loop through SFS files
# -------------------------
for f in "${SFS_FILES[@]}"; do
  pop="${f%.sfs}"
  echo "=== Running models for $pop ==="

  # Initialize option strings
  TWO_EPOCH_OPTS=""
  THREE_EPOCH_OPTS=""
  BOTTLER_OPTS=""

  # -------------------------
  # Population-specific params
  # -------------------------
  case "$pop" in
    pop1)
      TWO_EPOCH_OPTS="--p0 1.9547544792284623 0.6106831431388855 0.09498484432697296 --lower-bound 1.59 0.7 0.06 --upper-bound 3.23 1.31 0.11"
      THREE_EPOCH_OPTS="--p0 1.7099558624101532 2.800827919910784 0.4008142948150635 0.30388861894607544 0.1939658224582672 --lower-bound 0.015 0.21 0 0 0.1 --upper-bound 222 30 1.31 1.16 0.272"
      BOTTLER_OPTS="--p0 9.707912953770283 0.9886376338646479 0.8909459114074707 0.14061832427978516 --lower-bound 0.7 0.32 0.1 0.09 --upper-bound 185 4.8 2.1 0.162"
      ;;
    pop2)
      TWO_EPOCH_OPTS="--p0 73.90521976008975	0.03699106350541115	0.0460289902985096 --lower-bound 0.01 0.01 0.01 --upper-bound 1000 1000 0.5"
      THREE_EPOCH_OPTS="--p0 1.3201702340256993	0.6185986331440894	0.537236750125885	0.3081199526786804	0.11127930879592896 --lower-bound 0.01 0.01 0.01 0.01 0.05 --upper-bound 160 21 1.36 0.97 0.18"
      BOTTLER_OPTS="--p0 0.2015148167457137	4.703849988154666	0.20863455533981323	0.09461820125579834 --lower-bound 0.001 0.27 0.01 0.02 --upper-bound 8.6 81 0.84 0.17"
      ;;
    pop3)
      TWO_EPOCH_OPTS="--p0 0.02313769857125802	0.8297207355499268	0.5517538189888 --lower-bound 0.001 0.37 0.52 --upper-bound 0.12 1.29 0.58"
      THREE_EPOCH_OPTS="--p0 2.7920884343104255	0.10370450313281844	0.37054842710494995	0.5304405093193054	0.5844417810440063 --lower-bound 0.02 0.001 0.001 0.001 0.49 --upper-bound 338.8 2.4 1.3 1.42 0.68"
      BOTTLER_OPTS="--p0 0.012121897281214676	0.0020197023051249275	1.0290350914001465	0.5614206790924072 --lower-bound 0.001 0.001 0.001 0.52 --upper-bound 1.06 0.011 2.2 0.6"        # settings for AA-romB-26.sfs
      ;;
    *)
      echo "Warning: no custom parameters set for $pop"
      ;;
  esac

  # -------------------------
  # Run selected models
  # -------------------------
  for model in "${MODELS_TO_RUN[@]}"; do
    case "$model" in
      two)
        echo " > Running two_epoch_inbreeding"
        python3 dadi_1D_two_epoch.py "$f" $TWO_EPOCH_OPTS
        ;;
      three)
        echo " > Running three_epoch_inbreeding"
        python3 dadi_1D_three_epoch.py "$f" $THREE_EPOCH_OPTS
        ;;
      bottle)
        echo " > Running bottlegrowth"
        python3 dadi_1D_bottlegrowth.py "$f" $BOTTLER_OPTS
        ;;
      neutral)
        echo " > Running standard_neutral"
        python3 dadi_1D_neutral.py "$f"
        ;;
      *)
        echo "Unknown model: $model"
        ;;
    esac
  done

  echo ""
done
