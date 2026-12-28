#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Mark LaPointe
#
# fork-links-test.sh [DIR]: fail when a tracked file of this fork still names an
# upstream repository (OWNER/NAME, in a link or in text) that has a fork of its
# own. An upstream sync can bring such names back. Licences and notices name
# their real origin and are not read. DIR is any directory of the repository;
# the whole repository is searched. It does not check that the links answer.
# Exit 0: none. 1: upstream names found. 2: could not look.
set -u

UPSTREAM_FOUND=1
CANNOT_LOOK=2
GREP_NO_MATCH=1

# stop STATUS TEXT: the reason on standard error, then the exit status.
stop() {
	printf 'fork-links-test: %s\n' "$2" >&2
	exit "$1"
}

dir=${1:-$(dirname "$0")/..}
cd "$dir" || exit "$CANNOT_LOOK"
git rev-parse --git-dir >/dev/null || stop "$CANNOT_LOOK" "$dir is not a git repository"

# The names are in groups so that this file does not match itself.
triforge='Lejiww/(Triforge|Triforge-mods|Triforge-news)'
ficus='Ficus117/(LTTPItemChecklist|Triforge-KeepTheShovel|TriforgeKeybinder)'
crono='rages4calm/(Triforge-Cheats|Triforge-Hyrule-Below)'
voice='Vollstrecker1981/(triforge-vertonung)'
rest='[^] )>"]*'
upstream="($triforge|$ficus|$crono|$voice)(\$|[^A-Za-z0-9_-])"

# One record for each match, not for each line: a line can hold several.
found=$(git grep -noIiE "($upstream)$rest" -- ':/' ':(top,exclude)LICENSE' ':(top,exclude)THIRD-PARTY-NOTICES.txt')
status=$?
[ "$status" -eq 0 ] || [ "$status" -eq "$GREP_NO_MATCH" ] || stop "$CANNOT_LOOK" "git grep failed"

# Two things exist upstream only: a contributor's pull requests (a credit) and
# the wiki of the game (the guides), which GitHub does not copy to a fork.
found=$(printf '%s\n' "$found" | grep -v -e '/pulls?q=is%3Apr+author%3A' -e ':Lejiww[/]Triforge/wiki$' | grep .)
[ -z "$found" ] || stop "$UPSTREAM_FOUND" "FAIL, upstream is named instead of the forks:
$found"
echo "fork-links-test: ok"
