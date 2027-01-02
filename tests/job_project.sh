# Used by job_test.sh and job_broken_test.sh: a little project with one part and two open rows, in a folder of its own.
work=$(mktemp -d); cd "$work" || exit 1
failed=0
ok() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "BAD  $1: $2, not $3"; failed=1; fi; }
result() { "$@" > build/out.txt 2>&1 && echo green || echo red; }
mkdir -p tool app build; cp "$plugin"/project/tool/*.sh "$plugin"/project/tool/rules.awk tool/; cp "$plugin/project/.gitignore" .; printf '/app/quick\n' >> .gitignore
# A part whose test is: app/price holds 3.
cat > app/kit.sh <<'K'
case $1 in
  check) [ "$(cat price)" = 3 ] ;;
  try) grep -q "$(cat price)" test_price ;;
  tests) cat test_price ;;
  reads_plan) exit 1 ;;
  theme | packages | pictures) ;;
esac
K
printf '# X: Spec\nVersion: 0.1 · Status: APPROVED\n## 4. Features\n### F01 Prices\n| # | Given | When | Then |\n|---|---|---|---|\n| 1 | bread | buy | 3 |\n| 2 | nothing | buy | error |\n\nRelease: v1\n' > SPEC.md
printf '# X: Design\nVersion: 0.1 · Status: APPROVED\n' > DESIGN.md
printf '# X: Plan\nVersion: 0.1 · Status: APPROVED · Based on SPEC v0.1\n## 7. Build order\n| # | Build | Covers | Files | Depends on | Status |\n|---|---|---|---|---|---|\n| 1 | Setup | n/a | app | n/a | done |\n| 2 | The prices | F01 | app | 1 | todo |\n| 3 | The bill | F01 | app | 2 | todo |\n' > PLAN.md
echo 7 > app/price; echo none > app/test_price
git init -q . && git config user.email a@example.com && git config user.name a && git config core.autocrlf false; git add -A; git commit -qm start
JOB_NOW=1000000; export JOB_NOW; later() { JOB_NOW=$((JOB_NOW + $1 * 60)); }
