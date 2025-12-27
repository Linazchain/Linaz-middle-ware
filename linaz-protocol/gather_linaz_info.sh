#!/usr/bin/env bash
set -euo pipefail
OUT="linaz-environment-report-$(date +%Y%m%dT%H%M%S).txt"
echo "LINAZ ENV REPORT - $(date)" > "$OUT"
echo "== Basic system ==" >> "$OUT"
echo "PWD: $(pwd)" >> "$OUT"
echo "User: $(whoami 2>/dev/null || echo unknown)" >> "$OUT"
uname -a >> "$OUT" 2>&1 || true
echo "" >> "$OUT"

echo "== Git info ==" >> "$OUT"
git remote -v 2>>/dev/null || echo "no git remotes" >> "$OUT"
git rev-parse --abbrev-ref HEAD 2>>/dev/null || echo "no git repo / unknown branch" >> "$OUT"
git log -n 5 --pretty=format:'%h %ad %s' --date=iso 2>>/dev/null || true
echo "--- git status (porcelain) ---" >> "$OUT"
git status --porcelain 2>>/dev/null || true
echo "" >> "$OUT"

echo "== Node / NPM / Hardhat ==" >> "$OUT"
(node -v 2>&1 || echo "node not found") >> "$OUT"
(npm -v 2>&1 || echo "npm not found") >> "$OUT"
(npx --version 2>&1 || echo "npx not found") >> "$OUT"
echo "Hardhat CLI (first line):" >> "$OUT"
(npx hardhat --version 2>&1 || npx hardhat -v 2>&1 || echo "hardhat not installed") | sed -n '1,1p' >> "$OUT"
echo "" >> "$OUT"

echo "== package.json summary ==" >> "$OUT"
if [ -f package.json ]; then
  # show name/version/scripts and full file for completeness
  grep -E '"name"|"version"|"scripts"|"dependencies"|"devDependencies"' -n package.json 2>/dev/null | sed -n '1,200p' >> "$OUT" || true
  echo "--- full package.json ---" >> "$OUT"
  cat package.json >> "$OUT"
else
  echo "package.json not found" >> "$OUT"
fi
echo "" >> "$OUT"

echo "== Top-level node modules ==" >> "$OUT"
npm ls --depth=0 2>/dev/null | sed -n '1,200p' >> "$OUT" || echo "npm ls failed or node_modules missing" >> "$OUT"
echo "" >> "$OUT"

echo "== Project layout ==" >> "$OUT"
for d in contracts tests scripts frontend; do
  echo "=== $d ===" >> "$OUT"
  if [ -d "$d" ]; then
    find "$d" -maxdepth 2 -type f -print >> "$OUT"
  else
    echo "missing" >> "$OUT"
  fi
done
echo "" >> "$OUT"

echo "== Solidity pragmas found (contracts/) ==" >> "$OUT"
if [ -d contracts ]; then
  grep -R --line-number "pragma solidity" contracts || true
else
  echo "contracts/ not found" >> "$OUT"
fi >> "$OUT" 2>&1
echo "" >> "$OUT"

echo "== Hardhat config files ==" >> "$OUT"
ls -la hardhat.config.* 2>/dev/null >> "$OUT" || echo "none" >> "$OUT"
echo "" >> "$OUT"

echo "== Artifacts / cache / build ==" >> "$OUT"
for d in artifacts cache build; do
  if [ -d "$d" ]; then
    du -sh "$d" 2>/dev/null >> "$OUT" || true
    find "$d" -maxdepth 2 -type f -print | sed -n '1,200p' >> "$OUT"
  else
    echo "$d: missing" >> "$OUT"
  fi
done
echo "" >> "$OUT"

echo "== .env keys (values hidden) ==" >> "$OUT"
if [ -f .env ]; then
  # list variable NAMES only (hide values)
  grep -E '^[A-Za-z_][A-Za-z0-9_]*=' .env | sed 's/=.*//' >> "$OUT" || true
else
  echo ".env not found" >> "$OUT"
fi
echo "" >> "$OUT"

echo "== Common env vars present in environment (names only) ==" >> "$OUT"
env | grep -E 'POLYGON|PRIVATE_KEY|POLYGONSCAN|ETHERSCAN|INFURA|ALCHEMY|RPC|MNEMONIC' | sed 's/=.*//' | sed -n '1,200p' >> "$OUT" || true
echo "" >> "$OUT"

echo "== Network / ports (looking for hardhat/rpc) ==" >> "$OUT"
( ss -ltnp 2>/dev/null || netstat -ltnp 2>/dev/null ) 2>/dev/null | grep -E ':(8545|8546|30303)|LISTEN' | sed -n '1,200p' >> "$OUT" || echo "ss/netstat not available or no listen ports detected" >> "$OUT"
echo "" >> "$OUT"

echo "== Tests and last outputs ==" >> "$OUT"
if [ -d test ] || [ -d tests ]; then
  find tests test -maxdepth 2 -type f -print | sed -n '1,200p' >> "$OUT" || true
else
  echo "no tests dir" >> "$OUT"
fi
# try to capture last mocha/hardhat test summary files, if any
grep -R -n --color=never 'passing' test* 2>/dev/null | sed -n '1,200p' >> "$OUT" || true
echo "" >> "$OUT"

echo "== Helpful quick checks ==" >> "$OUT"
echo "Solidity compiler versions used in repo (solc pragma lines):" >> "$OUT"
grep -R --line-number "pragma solidity" . 2>/dev/null | sed -n '1,200p' >> "$OUT" || true
echo "" >> "$OUT"

echo "Report saved to: $OUT"
echo "---- first 200 lines of report ----"
sed -n '1,200p' "$OUT"
