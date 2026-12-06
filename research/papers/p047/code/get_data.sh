#!/bin/sh
# Re-download the Statlog German Credit data (1000 applicants, 20 attributes,
# label credit_risk: 1 = good). Mirror with decoded category labels.
set -e
mkdir -p "$(dirname "$0")/../data_cache"
curl -sSL -o "$(dirname "$0")/../data_cache/GermanCredit.csv" \
  https://raw.githubusercontent.com/selva86/datasets/master/GermanCredit.csv
