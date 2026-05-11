#!/bin/sh
set -eu

SUCCESS_OUTPUT=$(LEGACY_BATCH_KEY=demo-batch-key BATCH_OPERATOR_PIN=2468 ./bin/cobrix-claims-batch authorize CLM-1001 night-shift)
case "$SUCCESS_OUTPUT" in
  *AUTHZ_OK*) ;;
  *)
    echo "expected AUTHZ_OK from authorize command"
    exit 1
    ;;
esac

if LEGACY_BATCH_KEY=prod-batch-key BATCH_OPERATOR_PIN=9999 ./bin/cobrix-claims-batch authorize BAD-1 night-shift; then
  echo "expected invalid authorization to fail"
  exit 1
else
  STATUS=$?
  [ "$STATUS" -eq 1 ]
fi
