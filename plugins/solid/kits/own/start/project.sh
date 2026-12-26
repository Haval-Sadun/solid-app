# What this project's own tools do, started in the project folder. Written by /solid:adopt; belongs to the project.
check() { echo 'solid/project.sh: check is not filled in'; return 1; } # linter, types and all tests: everything that is green today; one failure → not 0
try() { echo 'solid/project.sh: try is not filled in'; return 1; }     # only the test files "$@"
tests() { git ls-files -co --exclude-standard | grep -E '(^|/)(test|tests|spec|__tests__)/|[._-](test|spec)\.'; } # lists all test files
