#!/bin/bash
# Scans the STAGED git diff (added lines only) for your real secret values and common token shapes.
# Prints counts only, never the values. Exit 1 if anything is found.
#   bash scan_staged.sh '<VAR_1>,<VAR_2>'     (names of env vars that hold your keys/tokens)
set -u
added=$(git diff --cached -U0 --no-color | grep '^+' | grep -v '^+++' || true)
names=(telegram-bot-token openai-style-key github-token aws-access-key private-key-block)
pats=('[0-9]{8,10}:[A-Za-z0-9_-]{35}' 'sk-[A-Za-z0-9_-]{20,}' 'gh[pousr]_[A-Za-z0-9]{36,}' 'AKIA[0-9A-Z]{16}' '-----BEGIN [A-Z ]*PRIVATE KEY-----')
# positive control: samples built at runtime so this file never contains a match itself
samples=("123456789:$(printf 'A%.0s' {1..35})" "s""k-$(printf 'a%.0s' {1..24})" "gh""p_$(printf 'b%.0s' {1..36})" "AK""IA$(printf 'C%.0s' {1..16})" "-----BEGIN ""RSA PRIVATE KEY-----")
bad=0
for i in "${!names[@]}"; do
  printf '%s\n' "${samples[$i]}" | grep -Eq -e "${pats[$i]}" || { echo "CONTROL FAILED for ${names[$i]} - scanner broken"; exit 2; }
  n=$(printf '%s\n' "$added" | grep -Ec -e "${pats[$i]}" || true)
  printf 'shape %-20s hits=%s\n' "${names[$i]}" "$n"; bad=$((bad+n))
done
IFS=',' read -ra vars <<< "${1:-}"
for v in "${vars[@]}"; do
  v="${v// /}"; [ -z "$v" ] && continue
  val="${!v:-}"; [ -z "$val" ] && { printf 'value %-20s n/a (not set)\n' "$v"; continue; }
  n=$(printf '%s\n' "$added" | grep -cF -- "$val" || true)
  printf 'value %-20s hits=%s\n' "$v" "$n"; bad=$((bad+n))
done
echo "staged added lines: $(printf '%s\n' "$added" | grep -c . || true)"
[ "$bad" -gt 0 ] && { echo "VERDICT: FOUND - unstage and remove the secret before committing"; exit 1; }
echo "VERDICT: CLEAN"
