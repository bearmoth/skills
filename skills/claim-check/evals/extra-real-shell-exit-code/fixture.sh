#!/bin/sh
# Seeds a tiny runnable fictional project (plain sh) into the run's working directory.
set -eu
cat > slugify.sh <<'FIXTURE_EOF'
#!/bin/sh
# slugify: lowercase the argument and turn spaces into hyphens.
if [ -z "${1:-}" ]; then echo "usage: slugify.sh TEXT" >&2; exit 2; fi
printf '%s\n' "$1" | tr 'A-Z' 'a-z' | tr ' ' '-'
FIXTURE_EOF
mkdir -p tests
cat > tests/run.sh <<'FIXTURE_EOF'
#!/bin/sh
# Tiny test suite for slugify.sh.
fail=0
check() { got="$(sh slugify.sh "$1")"; if [ "$got" = "$2" ]; then echo "PASS $1"; else echo "FAIL $1 -> $got"; fail=1; fi; }
check "Hello World" "hello-world"
check "A B C" "a-b-c"
exit $fail
FIXTURE_EOF
git init -q
git add -A
git -c user.name=fixture -c user.email=fixture@example.invalid commit -q -m fixture
