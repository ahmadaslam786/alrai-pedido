#!/bin/zsh
# Deploy ALRAI Pedido: commit + push, wait for Pages, verify.
set -e
cd ~/alrai-site
git add -A
git commit -q -m "$1" || true
git push -q && echo "pushed"
T=$(cat ~/.doughndoner_gh_token)
API=https://api.github.com/repos/ahmadaslam786/alrai-pedido
sleep 8
for i in $(seq 1 24); do
  r=$(curl -s -H "Authorization: Bearer $T" "$API/actions/runs?per_page=1" | python3 -c "import json,sys; d=json.load(sys.stdin)['workflow_runs'][0]; print(d['status'], d.get('conclusion'))")
  echo "$i: $r"; case "$r" in completed*) break;; esac; sleep 10
done
sleep 6
for f in index.html logo.png sw.js manifest.webmanifest apple-touch-icon.png; do
  printf "%s=%s  " "$f" "$(curl -s -o /dev/null -w '%{http_code}' https://ahmadaslam786.github.io/alrai-pedido/$f)"
done; echo
cp ~/alrai-site/{index.html,sw.js,manifest.webmanifest} ~/Documents/Pedidos/ 2>/dev/null || true
echo "copies refreshed"
