#!/bin/sh
set -euo pipefail
JM="/opt/apache-jmeter-5.5/bin/jmeter"

rm -rf /work/results/html-report

"$JM" -n \
  -t /work/test-plans/api-performance.jmx \
  -p /work/config/test.properties \
  -l /work/results/results.jtl \
  -j /work/results/jmeter.log >/dev/null 2>&1

"$JM" -g /work/results/results.jtl \
  -o /work/results/html-report -f >/dev/null 2>&1

if [ -f /work/config/check-thresholds.sh ]; then
  sh /work/config/check-thresholds.sh /work/results/results.jtl
fi
