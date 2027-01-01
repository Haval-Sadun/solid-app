# The rules that a machine can check in the documents, for every technology. Started by check.sh; prints one line per mistake.
# "role" says which kind of file is being read. Written for every awk (macOS, Linux, Git for Windows).
function error(text) { print "rules: " text; errors++ }
function trim(text) { gsub(/^[ \t`]+|[ \t\r`]+$/, "", text); return text }
# Fills into[1..n] with every place where the pattern stands in the text, returns n.
function collect(text, pattern, into,   n) { n = 0; while (match(text, pattern)) { into[++n] = substr(text, RSTART, RLENGTH); text = substr(text, RSTART + RLENGTH) } return n }

{ sub(/\r$/, "") }
FNR == 1 { section = ""; feature = "" }
/^## / { section = $0 }
(role == "spec" || role == "design" || role == "plan") && FNR < 6 && /Status: APPROVED/ { approved[FILENAME] = 1 }
(role == "spec" || role == "design" || role == "plan") && match($0, /[{][{][^}]*[}][}]/) && !(FILENAME in blank) { blank[FILENAME] = substr($0, RSTART, RLENGTH) }

role == "spec" && /^#+ / { feature = ""; if ($2 ~ /^F[0-9]+$/) { feature = $2; if (feature in specFeature) error(feature " is in the spec twice"); specFeature[feature] = 1 } }
role == "spec" && feature != "" && /^\| *[0-9]+ *\|/ && !/\(removed/ { split($0, cell, "|"); id = feature " " trim(cell[2]); if (id in seenRow) error(feature " has row " trim(cell[2]) " twice: a test could not say which one it means"); seenRow[id] = 1; specRow[++specRows] = id }
role == "spec" && /^\| *S[0-9]+ *\|/ { split($0, cell, "|"); screen[tolower(trim(cell[2]))] = $0 }

role == "design" && section ~ /^## 2\./ && /^\|/ { split($0, cell, "|"); name = trim(cell[2]); n = collect(toupper($0), "#[0-9A-F][0-9A-F][0-9A-F][0-9A-F][0-9A-F][0-9A-F]", hex); for (i = 1; i <= n; i++) { wanted[hex[i]] = 1; colour[name " " hex[i]] = 1; colours++ } }
role == "design" && section ~ /^## 3\./ && /^\| *`[A-Za-z0-9]+` *\| *-?[0-9.]+ *\|/ { split($0, cell, "|"); size[trim(cell[2])] = trim(cell[3]) + 0 }

role == "plan" && /^\| *D[0-9]+ *\|.*\| *Accepted *\|/ { decided = decided $0 }
role == "plan" && section ~ /Build order/ && /^\| *[0-9]+ *\|/ {
  n = split($0, cell, "|"); status = trim(cell[n - 1])
  if (status !~ /^(todo|done|dropped)$/) error("PLAN row " trim(cell[2]) ": the status is todo, done or dropped, not \"" status "\"")
  m = collect(cell[4], "F[0-9]+", ids)
  for (i = 1; i <= m; i++) if (status == "done") built[ids[i]] = 1; else if (status != "dropped") open[ids[i]] = 1
}
role == "plan" && section ~ /Manual checks/ { manual = manual " " $0 }

role == "preview" {
  n = collect($0, "--[A-Za-z0-9-]+: *(#[0-9a-fA-F]+|-?[0-9.]+px)", variable)
  for (i = 1; i <= n; i++) {
    name = variable[i]; value = name; sub(/^--/, "", name); sub(/:.*/, "", name); sub(/^[^:]*: */, "", value)
    if (value ~ /^#/) { if (!((name " " toupper(value)) in colour)) error(FILENAME " draws " name " with " value ", DESIGN.md does not") }
    else if (!(name in size) || size[name] != value + 0) error(FILENAME " draws " name " with " value ", DESIGN.md says " (name in size ? size[name] : "nothing"))
  }
  n = collect($0, "id=\"s[0-9]+[a-z0-9_]*_(light|dark)\"", state)
  for (i = 1; i <= n; i++) { name = substr(state[i], 5); sub(/(_phone|_desktop)?_(light|dark)"$/, "", name); drawn[name] = 1 }
}

# Theme: lines "name value", value = number or #RRGGBB, as the kit reads them from the theme file.
role == "theme" && NF == 2 { themes = 1; if ($2 ~ /^#/) used[toupper($2)] = 1; else { named[$1] = $2 + 0; if (!($1 in size) || size[$1] != $2 + 0) error($1 " is " $2 " in the theme, DESIGN.md says " ($1 in size ? size[$1] : "nothing")) } }
role == "packages" && NF { packages[$1] = 1 }
role == "tests" && $0 == "solid: no pictures" { noPictures = 1 }
role == "tests" { tests = tests " " tolower($0) }

END {
  gsub(/["`\047]/, "\"", tests)
  for (name in blank) if (name in approved) error(name " is approved, but " blank[name] " is not filled in")
  if (themes) {
    if (!colours) error("DESIGN.md has no colours yet: /solid:design")
    for (name in used) if (!(name in wanted)) error(name " is in the theme, but not in DESIGN.md")
    for (name in wanted) if (!(name in used)) error(name " is in DESIGN.md, but not in the theme")
    for (name in size) if (!(name in named)) error(name " is in DESIGN.md section 3, but not in the theme")
  }
  for (name in packages) if (!index(decided, "`" name "`") && !index(decided, "`" name " ") && !index(decided, "`" name "@")) error("the package " name " is in no accepted decision (D..) of PLAN.md; its name stands there as `" name "`")
  for (i = 1; i <= specRows; i++) {
    split(specRow[i], part, " ")
    if (!(part[1] in built) || part[1] in open) continue
    if (tests !~ (tolower(part[1]) "([ _]row[0-9]+)*[ _]row" part[2] "[^0-9]") && manual !~ (part[1] " r" part[2] "([^0-9]|$)")) error(part[1] " row " part[2] " has no test and no manual check")
  }
  if (!noPictures) for (name in drawn) {
    id = name; sub(/_.*/, "", id); m = collect(screen[id], "F[0-9]+", ids); ready = 0
    for (i = 1; i <= m; i++) { if (ids[i] in open) { ready = 0; break } if (ids[i] in built) ready = 1 }
    if (ready && tests !~ ("checkpage(async)?\\( *\"" name "\"")) error("the drawn state " name " has no checkPage(\"" name "\", …)")
  }
  exit errors > 0
}
