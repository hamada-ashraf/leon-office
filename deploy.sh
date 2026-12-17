#!/bin/bash
set -e
cd /tmp/deploy
if ! git diff --quiet -- activities.json; then
  git add activities.json
  git -c user.name=Instinct -c user.email=instinct@localhost commit -q -m "Update daily activity lines"
fi
TS=$(git log -1 --format=%cI -- activities.json)
python3 - "$TS" <<'PYEOF'
import sys, re
ts = sys.argv[1]
p = '/tmp/deploy/index.html'
s = open(p, encoding='utf-8').read()
pat = re.compile(r'var DATA_UPDATED\s*=\s*"[^"]*";')
if not pat.search(s):
    raise SystemExit('FATAL: DATA_UPDATED placeholder not found in index.html')
s2 = pat.sub('var DATA_UPDATED = "%s";' % ts, s, count=1)
open(p, 'w', encoding='utf-8').write(s2)
print('stamp', ts)
PYEOF
git add -A
git -c user.name=Instinct -c user.email=instinct@localhost commit -q -m "Deploy: stamp activity time" || true
GIT_SSH_COMMAND='ssh -i ~/.ssh/id_ed25519 -o StrictHostKeyChecking=no' git push git@github.com:hamada-ashraf/leon-office.git main:main 2>&1 | tail -2
