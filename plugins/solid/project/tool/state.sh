# tree = the number git gives to all files as they are now, new ones included; the owner's staged files stay as they are.
tree() {
  index=$(mktemp) || return # cp -p: git needs the time of its index to notice a change in the same second
  cp -p "${GIT_INDEX_FILE:-$(git rev-parse --git-path index 2>/dev/null)}" "$index" 2>/dev/null || rm -f "$index"
  (GIT_INDEX_FILE=$index; export GIT_INDEX_FILE; git add -A . 2>/dev/null && git write-tree 2>/dev/null)
  rm -f "$index"
}
# state <part> = one number for everything a check can read. The same number → the same result, so it need not run again.
# Left out: documents that no check of a part reads (tool/rules.awk reads them every time). In it: .env, and the day, because of installed tools and tests that use the date.
# No git, or a file git cannot read → empty: then nothing is remembered.
state() {
  files=$(tree); if [ -z "$files" ]; then return; fi
  plan='|PLAN[.]md|plan/[^/]*[.]md'; reads=1
  if [ -f "$1/kit.sh" ]; then (cd "$1" && sh kit.sh reads_plan > /dev/null); reads=$?; fi
  if [ $reads != 1 ]; then plan=; fi # only a clear no (1) leaves the plan out
  out="^(SPEC[.]md|DESIGN[.]md|CLAUDE[.]md|README[.]md|spec/[^/]*[.]md|docs/[^/]*[.]md$plan)$"
  if [ $reads = 2 ]; then out='^$'; fi # its tests read documents: every one counts
  { git ls-tree -r "$files" | awk -F'\t' -v out="$out" '$2 !~ out'
    cat .env */.env 2>/dev/null; date +%Y-%m-%d; } | cksum | tr ' ' -
}
