#!/usr/bin/env bash

set -euo pipefail

repo="$HOME/dev/dotfiles"
sandbox="$(mktemp -d)"
passed=0
failed=0

trap 'rm -rf -- "$sandbox"' EXIT

test_home="$sandbox/home"
test_repo="$test_home/dev/dotfiles"

mkdir -p "$test_repo"

# Copy project into isolated environment.
cp -a "$repo/bin" "$test_repo/"
cp -a "$repo/lib" "$test_repo/"

mkdir -p "$test_repo/manifests"
mkdir -p "$test_repo/fixtures"

# Simulate a Garuda machine for repeatable tests.
cat > "$test_repo/bin/dotprofile" <<'EOF'
#!/usr/bin/env bash
echo garuda
EOF

# Create sample configuration.
echo "sample configuration" > "$test_repo/fixtures/example.conf"

echo 'fixtures/example.conf|.config/example.conf' \
    > "$test_repo/manifests/common.links"

touch "$test_repo/manifests/garuda.links"

manager() {
    HOME="$test_home" bash "$test_repo/bin/link-dotfiles" "$@"
}

report() {
    if [[ "$1" == "pass" ]]; then
        printf '[PASS] %s\n' "$2"
        ((passed+=1))
    else
        printf '[FAIL] %s\n' "$2"
        ((failed+=1))
    fi
}

echo "========================================"
echo "          DOTFILES TEST SUITE"
echo "========================================"
echo

# Test 1: Dry run must not create files.
if manager --dry-run >/dev/null 2>&1 &&
   [[ ! -e "$test_home/.config" ]]; then
    report pass "Dry run does not modify configuration"
else
    report fail "Dry run does not modify configuration"
fi

# Test 2: Create symbolic link.
if manager >/dev/null 2>&1 &&
   [[ -L "$test_home/.config/example.conf" ]] &&
   [[ "$(readlink -f "$test_home/.config/example.conf")" == "$test_repo/fixtures/example.conf" ]];
then
    report pass "Symbolic link creation"
else
    report fail "Symbolic link creation"
fi

# Test 3: Repeated execution.
if output="$(manager 2>&1)" &&
   [[ "$output" == *"Already linked"* ]]; then
    report pass "Idempotent execution"
else
    report fail "Idempotent execution"
fi

# Test 4: Reject incompatible profiles.
if manager --profile cachyos >/dev/null 2>&1; then
    report fail "Incompatible profile rejected"
else
    report pass "Incompatible profile rejected"
fi

# Test 5: Reject missing source files.
echo 'missing.conf|.config/missing.conf' \
    >> "$test_repo/manifests/common.links"

if manager >/dev/null 2>&1; then
    report fail "Missing source rejected"
else
    report pass "Missing source rejected"
fi

# Reset manifest.
echo 'fixtures/example.conf|.config/example.conf' \
    > "$test_repo/manifests/common.links"

# Test 6: Reject duplicate destinations.
echo 'fixtures/example.conf|.config/example.conf' \
    >> "$test_repo/manifests/common.links"

if manager >/dev/null 2>&1; then
    report fail "Duplicate destination rejected"
else
    report pass "Duplicate destination rejected"
fi

# Reset manifest.
echo 'fixtures/example.conf|.config/example.conf' \
    > "$test_repo/manifests/common.links"

# Test 7: Reject path traversal.
echo 'fixtures/example.conf|.config/../outside.conf' \
    >> "$test_repo/manifests/common.links"

if manager >/dev/null 2>&1; then
    report fail "Path traversal rejected"
else
    report pass "Path traversal rejected"
fi

# Reset manifest.
echo 'fixtures/example.conf|.config/example.conf' \
    > "$test_repo/manifests/common.links"

# Test 8: Back up existing configuration.
rm "$test_home/.config/example.conf"

echo "original configuration" \
    > "$test_home/.config/example.conf"

if manager >/dev/null 2>&1 &&
   [[ -L "$test_home/.config/example.conf" ]] &&
   find "$test_home/.local/state/dotfiles-backup" \
       -type f -name example.conf \
       -exec grep -lx 'original configuration' {} \; |
       grep -q .; then
    report pass "Existing configuration backed up"
else
    report fail "Existing configuration backed up"
fi
# Test 9: Reject a parent symlink pointing into the repository.
ln -s "$test_repo/fixtures" "$test_home/.config/unsafe"

printf '%s\n' \
    'fixtures/example.conf|.config/new.conf' \
    'fixtures/example.conf|.config/unsafe/example.conf' \
    > "$test_repo/manifests/common.links"

if output="$(manager 2>&1)"; then
    report fail "Repository parent symlink rejected"
elif [[ "$output" == *"Unsafe parent symbolic link"* ]] &&
     [[ ! -e "$test_home/.config/new.conf" ]] &&
     [[ ! -L "$test_home/.config/new.conf" ]] &&
     [[ ! -L "$test_repo/fixtures/example.conf" ]] &&
     grep -Fxq "sample configuration" "$test_repo/fixtures/example.conf"; then
    report pass "Repository parent symlink rejected"
else
    report fail "Repository parent symlink rejected"
fi

rm "$test_home/.config/unsafe"

# Test 10: Reject a parent symlink pointing elsewhere.
mkdir -p "$sandbox/external"

ln -s "$sandbox/external" "$test_home/.config/unsafe"

if output="$(manager 2>&1)"; then
    report fail "External parent symlink rejected"
elif [[ "$output" == *"Unsafe parent symbolic link"* ]] &&
     [[ ! -e "$sandbox/external/example.conf" ]] &&
     [[ ! -e "$test_home/.config/new.conf" ]]; then
    report pass "External parent symlink rejected"
else
    report fail "External parent symlink rejected"
fi

rm "$test_home/.config/unsafe"

# Test 11: Reject a dangling parent symlink.
ln -s "$sandbox/nonexistent" "$test_home/.config/unsafe"

if output="$(manager 2>&1)"; then
    report fail "Dangling parent symlink rejected"
elif [[ "$output" == *"Unsafe parent symbolic link"* ]] &&
     [[ -L "$test_home/.config/unsafe" ]] &&
     [[ ! -e "$test_home/.config/new.conf" ]]; then
    report pass "Dangling parent symlink rejected"
else
    report fail "Dangling parent symlink rejected"
fi

rm "$test_home/.config/unsafe"

# Restore the original test manifest.
echo 'fixtures/example.conf|.config/example.conf' \
    > "$test_repo/manifests/common.links"


echo
echo "========================================"
echo "Passed: $passed"
echo "Failed: $failed"
echo "========================================"

exit "$((failed > 0))"
