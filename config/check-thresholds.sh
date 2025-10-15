#!/bin/sh

set -eu

if [ $# -lt 1 ]; then
  echo "Usage: $0 <results.jtl>" >&2
  exit 2
fi

JTL="$1"
if [ ! -f "$JTL" ]; then
  echo "FAIL: File not found: $JTL" >&2
  exit 1
fi

TOTAL=$(tail -n +2 "$JTL" | wc -l | tr -d ' ')
if [ "$TOTAL" -eq 0 ]; then
  echo "FAIL: No samples found in $JTL"
  exit 1
fi

POS=$(awk -v n="$TOTAL" 'BEGIN{printf("%d", (n*95 + 99)/100)}')
P95=$(tail -n +2 "$JTL" | cut -d',' -f2 | sort -n | awk -v p="$POS" 'NR==p{print; exit}')

ERR=$(tail -n +2 "$JTL" | awk -F',' '{t++; if($8!="true")e++} END{ if(t==0){print 0}else{printf("%.4f", (e*100.0)/t)} }')

TH_P95=500    # ms
TH_ERR=1.0    # %


echo "Métricas -> P95: ${P95} ms | Ratio de Error: ${ERR}%"

FAIL=0
awk -v p="$P95" -v th="$TH_P95" 'BEGIN{ if(p+0>th+0){print "Fallo: P95 (" p " ms) > " th " ms"; exit 1}}' || FAIL=1
awk -v er="$ERR" -v th="$TH_ERR" 'BEGIN{ if(er+0>th+0){print "Fallo: Ratio de Error (" er "%) > " th "%"; exit 1}}' || FAIL=1


if [ "$FAIL" -ne 0 ]; then
  exit 1
fi
echo "ÉXITO: Todos los umbrales definidos fueron alcanzados."


