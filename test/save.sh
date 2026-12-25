#!/bin/bash
# Mette i risultati in un ramo separato, cosi' si possono leggere con git
set -e
git config user.name test; git config user.email test@users.noreply.github.com
cp -r results /tmp/results; git checkout -q --orphan "results-$1"; git rm -rfq . ; git clean -fdxq; cp -r /tmp/results/. .; git add -A; git commit -qm "results $1 $GITHUB_SHA"; git push -qf origin "results-$1"
