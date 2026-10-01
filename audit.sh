#!/usr/bin/env bash
# Runs `apiglow audit` with the action's inputs: every report in one run, the
# exit status passed through — 0 passed, 1 a check failed, 2 the audit could
# not run.
set -uo pipefail

args=()
while IFS= read -r line; do
  line="${line#"${line%%[![:space:]]*}"}"
  line="${line%"${line##*[![:space:]]}"}"
  [[ -n "$line" ]] && args+=("$line")
done <<< "$INPUT_SCHEMA"
[[ -n "$INPUT_CONFIG" ]] && args+=(--config "$INPUT_CONFIG")
[[ -n "$INPUT_BASELINE" ]] && args+=(--baseline "$INPUT_BASELINE")
args+=(--fail-on "$INPUT_FAIL_ON" --min-severity "$INPUT_MIN_SEVERITY")

report="$RUNNER_TEMP/apiglow-audit.json"
args+=(--report "json=$report")
# Workflow commands on stdout are what GitHub turns into annotations; without
# them the console report goes to the log instead.
if [[ "$INPUT_ANNOTATIONS" == "true" ]]; then
  args+=(--format github)
else
  args+=(--format text)
fi
[[ "$INPUT_SUMMARY" == "true" ]] && args+=(--report "markdown=$GITHUB_STEP_SUMMARY")
sarif=""
if [[ "$INPUT_SARIF" == "true" ]]; then
  sarif="$RUNNER_TEMP/apiglow-audit.sarif"
  args+=(--report "sarif=$sarif")
fi
if [[ -n "$INPUT_ARGS" ]]; then
  read -r -a extra <<< "$INPUT_ARGS"
  args+=("${extra[@]}")
fi

npx --yes "apiglow@$INPUT_VERSION" audit "${args[@]}"
code=$?

[[ -f "$report" ]] || report=""
[[ -n "$sarif" && -f "$sarif" ]] || sarif=""
{
  echo "passed=$([[ $code -eq 0 ]] && echo true || echo false)"
  echo "report=$report"
  echo "sarif=$sarif"
} >> "$GITHUB_OUTPUT"
exit "$code"
