#!/bin/sh
# Rewrite the three draft commits with a real author identity, add the DCO
# sign-off to every patch and regenerate the series with the cover letter.
#
# usage: ./prepare.sh "Real Name" "real@email"
set -eu

[ $# -ge 2 ] || { echo "usage: $0 'Real Name' 'real@email'" >&2; exit 1; }
NAME=$1
EMAIL=$2

cd "$(dirname "$0")/repo"
git config user.name "$NAME"
git config user.email "$EMAIL"

# Re-author and sign off the three patches.
git rebase --exec 'git commit --amend --no-edit --reset-author -s' HEAD~3 >/dev/null

rm -rf ../patches
git format-patch -3 --cover-letter -o ../patches >/dev/null

python3 - "$NAME" <<'PY'
import pathlib, re, sys
cover = pathlib.Path('../patches/0000-cover-letter.patch')
text = cover.read_text()
blurb = pathlib.Path('../cover-letter.txt').read_text().strip()
text = text.replace('*** SUBJECT HERE ***',
                    'platform/x86: huawei-wmi: support HONOR MagicBook series hotkeys')
text = text.replace('*** BLURB HERE ***', blurb)
text = re.sub(r'^.*\(3\):$', 'HONOR MagicBook series support (3):', text, flags=re.M)
cover.write_text(text)
print('cover letter updated')
PY

echo "series regenerated in $(cd .. && pwd)/patches"
