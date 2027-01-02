# The rules that a machine can check in the documents, for every technology. Started by check.sh; prints one line per mistake.
# "role" says which kind of file is being read. Written for every awk (macOS, Linux, Git for Windows).
function error(text) { print "rules: " text; errors++ }
function trim(text) { gsub(/^[ \t`]+|[ \t\r`]+$/, "", text); return text }
# Fills into[1..n] with every place where the pattern stands in the text, returns n.
function collect(text, pattern, into,   n) { n = 0; while (match(text, pattern)) { into[++n] = substr(text, RSTART, RLENGTH); text = substr(text, RSTART + RLENGTH) } return n }
# The ID at the start of a word, also as "F01:" or "**F01**".
function idOf(word, letters) { gsub(/[*`]/, "", word); return match(word, "^" letters "[0-9]+") && substr(word, RLENGTH + 1, 1) !~ /[A-Za-z0-9_]/ ? substr(word, 1, RLENGTH) : "" }
function once(id, where) { if (id in given) error(id " is " where " twice: the later one needs a new number"); given[id] = 1 }

{ sub(/\r$/, "") }
role == "spec" || role == "design" || role == "plan" { gsub(/\\[|]/, "/") } # "\|" is a sign inside a cell, not its edge
FNR == 1 { section = ""; feature = ""; comment = 0; off = 0; carry = "" }
/^## / { section = $0 }
(role == "spec" || role == "design" || role == "plan") && FNR < 6 && /Status: APPROVED/ { approved[FILENAME] = 1; ready[role] = 1 }
(role == "spec" || role == "design" || role == "plan") && match($0, /[{][{][^}]*[}][}]/) && !(FILENAME in blank) { blank[FILENAME] = substr($0, RSTART, RLENGTH) }
role == "guide" && /^Parts: .*[{][{]/ { noParts = 1 }

role == "spec" && FNR < 6 && version == "" && match($0, /Version: *[0-9][0-9.]*/) { version = substr($0, RSTART, RLENGTH); gsub(/^[^0-9]*|[.]$/, "", version) }
role == "spec" && /^#+ / { feature = idOf($2, "F"); if (feature != "") { if (feature in specFeature) error(feature " is in the spec twice"); specFeature[feature] = 1; features[++featureCount] = feature; if (/\(removed/) gone[feature] = 1 } }
role == "spec" && feature != "" && /^\**Release:/ { text = $0; gsub(/[*]/, "", text); split(text, word, " "); release[feature] = word[2] }
role == "spec" && feature != "" && /^\| *[0-9]+ *\|/ && !/\(removed/ { split($0, cell, "|"); id = feature " " trim(cell[2]); if (id in seenRow) error(feature " has row " trim(cell[2]) " twice: a test could not say which one it means"); seenRow[id] = 1; specRow[++specRows] = id }
role == "spec" && /^\| *S[0-9]+ *\|/ { split($0, cell, "|"); if (section ~ /Screens/) once(trim(cell[2]), "in the spec"); screen[tolower(trim(cell[2]))] = $0 }
role == "spec" && section ~ /Rules/ && /^[-*] +\**BR[0-9]/ { once(idOf($2, "BR"), "in the spec") }

role == "design" && section ~ /^## 2\./ && /^\|/ { split($0, cell, "|"); name = trim(cell[2]); n = collect(toupper($0), "#[0-9A-F][0-9A-F][0-9A-F][0-9A-F][0-9A-F][0-9A-F]", hex); for (i = 1; i <= n; i++) { wanted[hex[i]] = 1; colour[name " " hex[i]] = 1; colours++ } }
role == "design" && section ~ /^## 3\./ && /^\| *`[A-Za-z0-9]+` *\| *-?[0-9.]+ *\|/ { split($0, cell, "|"); size[trim(cell[2])] = trim(cell[3]) + 0 }

role == "plan" && FNR < 6 && base == "" && match($0, /Based on SPEC v[0-9][0-9.]*/) { base = substr($0, RSTART, RLENGTH); gsub(/^[^0-9]*|[.]$/, "", base) }
role == "plan" && FNR == 1 && match(FILENAME, /release-[0-9][0-9.]*[.]md$/) { text = substr(FILENAME, RSTART + 8, RLENGTH - 11); releases++; planned["v" text] = 1 }
role == "plan" && section ~ /Decisions/ && /^\| *D[0-9]+ *\|/ { split($0, cell, "|"); once(trim(cell[2]), "in the plan") }
role == "plan" && section ~ /Feedback/ && /^\| *FB-[0-9]+ *\|/ { split($0, cell, "|"); once(trim(cell[2]), "in the feedback log") }
role == "plan" && /^\| *D[0-9]+ *\|.*\| *Accepted *\|/ { decided = decided $0 }
role == "plan" && section ~ /Build order/ && /^\| *[0-9]+ *\|/ {
  n = split($0, cell, "|"); status = trim(cell[n - 1]); row = trim(cell[2])
  once("PLAN row " (row + 0), "there")
  if (status !~ /^(todo|done|dropped)$/) error("PLAN row " row ": the status is todo, done or dropped, not \"" status "\"")
  if (match(cell[4], /F[0-9]+ *(-|–|—|[.][.]+|to|bis) *F?[0-9]+/)) error("PLAN row " row " covers \"" substr(cell[4], RSTART, RLENGTH) "\": write every ID")
  m = collect(cell[4], "F[0-9]+", ids)
  for (i = 1; i <= m; i++) {
    if (status == "done") built[ids[i]] = 1; else if (status != "dropped") open[ids[i]] = 1
    if (status != "dropped") { covered[ids[i]] = 1; if (featureCount && !(ids[i] in specFeature)) error("PLAN row " row " covers " ids[i] ", which is not in the spec") }
  }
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

# Of the tests only the names of rows and pages are kept. A comment is no test, and neither is one that is switched off.
role == "tests" && $0 == "solid: no pictures" { noPictures = 1 }
role == "tests" {
  line = tolower($0)
  if (comment) { if (line ~ /[*][\/]/) comment = 0; next }
  if (line ~ /^[ \t]*[\/][*]/) { if (line !~ /[*][\/]/) comment = 1; next }
  if (line ~ /^[ \t]*([\/][\/]|#|[*]|<!--)/) next
  if (line ~ /^[ \t]*(@[a-z.]*(skip|xfail|ignore|disabled)|\[(ignore|[a-z]+(\(.*)?skip *=))/ && line !~ /skipif/) off = 1
  n = collect(line, "f[0-9]+([ _]row[0-9]+)+", hit)
  if (!(off || line ~ /(^|[^a-z0-9_.])(x(it|test|describe)|(test|it|describe|suite)([.][a-z]+)?[.](skip|todo|fixme))\(|(^|[^a-z0-9_])skip: *(true|["\047])/))
    for (i = 1; i <= n; i++) { m = split(hit[i], piece, /[ _]row/); for (k = 2; k <= m; k++) tested[toupper(piece[1]) " " piece[k]] = 1 }
  if (n || line !~ /^[ \t]*([@\[]|$)/) off = 0
  if (carry == "" && line !~ /checkpage/) next
  gsub(/["`\047]/, "\"", line); line = carry line
  n = collect(line, "checkpage(async)?\\([ \t]*\"[^\"]*\"", hit)
  for (i = 1; i <= n; i++) { split(hit[i], piece, "\""); checked[piece[2]] = 1 }
  carry = line ~ /checkpage(async)?\([ \t]*$/ ? "checkpage(" : ""
}

END {
  for (name in blank) if (name in approved) error(name " is approved, but " blank[name] " is not filled in")
  if (noParts && ready["plan"]) error("CLAUDE.md: the line \"Parts\" is not filled in")
  if (themes) {
    if (!colours) error("DESIGN.md has no colours yet: /solid:design")
    for (name in used) if (!(name in wanted)) error(name " is in the theme, but not in DESIGN.md")
    for (name in wanted) if (!(name in used)) error(name " is in DESIGN.md, but not in the theme")
    for (name in size) if (!(name in named)) error(name " is in DESIGN.md section 3, but not in the theme")
  }
  for (name in packages) if (!index(decided, "`" name "`") && !index(decided, "`" name " ") && !index(decided, "`" name "@")) error("the package " name " is in no accepted decision (D..) of PLAN.md; its name stands there as `" name "`")
  # Only a plan that was made for this spec can have forgotten something; of a big project the releases that have a plan file.
  if (ready["plan"] && version != "" && version == base) for (i = 1; i <= featureCount; i++) {
    id = features[i]
    if (!(id in covered) && !(id in gone) && (releases ? (release[id] in planned) : release[id] == "v1")) error(id " belongs to " release[id] ", but no row of the build order covers it")
  }
  for (i = 1; i <= specRows; i++) {
    split(specRow[i], part, " ")
    if (!(part[1] in built) || part[1] in open) continue
    if (!(specRow[i] in tested) && manual !~ (part[1] " r" part[2] "([^0-9]|$)")) error(part[1] " row " part[2] " has no test and no manual check")
  }
  if (!noPictures) for (name in drawn) {
    id = name; sub(/_.*/, "", id); m = collect(screen[id], "F[0-9]+", ids); done = 0
    for (i = 1; i <= m; i++) { if (ids[i] in open) { done = 0; break } if (ids[i] in built) done = 1 }
    if (done && !(name in checked)) error("the drawn state " name " has no checkPage(\"" name "\", …)")
  }
  exit errors > 0
}
