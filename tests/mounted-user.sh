#!/bin/bash
set -eu
filter="$(dirname "$0")/../package/mounted-user.awk"
detect() { LC_ALL=C /usr/bin/awk -v target='192.0.2.1/Team%20Files' -v owner='localuser' -f "$filter"; }
row() { printf '//%s on /Volumes/mounted share (smbfs, nodev, nosuid, mounted by %s)\n' "$1" "${2:-localuser}"; }
target='192.0.2.1/Team%20Files'
valid=$(row "designer@$target")
[[ $(printf '%s\n' "$(row 'other@192.0.2.11/Team%20Files')" "$(row "other@${target}2")" "$(row "other@$target" anotherlocal)" "$valid" "$valid" | detect) == designer ]]
for unusable in '' "$target" "guest@$target" "DOMAIN;designer@$target" "a:b@$target"; do
    if row "$unusable" | detect; then exit 1; fi
done
if printf '%s\n' "$valid" "$(row "other@$target")" | detect; then exit 1; fi
if row "designer@$target" anotherlocal | detect; then exit 1; fi
echo 'Verified exact share and mount owner, ambiguous accounts and manual fallback.'
