#!/usr/bin/env bash

set -euo pipefail

repo="$HOME/dev/dotfiles"
sandbox="$(mktemp -d)"
passed=0
failed=0

trap 'rm -rf -- "$sandbox"' EXIT

export HOME="$sandbox/home"

test_repo="$HOME/dev/dotfiles"
backup_root="$HOME/.local/state/dotfiles-snapshots"

mkdir -p "$test_repo"

cp -a "$repo/bin" "$test_repo/"
cp -a "$repo/lib" "$test_repo/"

mkdir -p "$test_repo/manifests"
mkdir -p "$test_repo/fixtures"

# Simulate Garuda.
cat > "$test_repo/bin/dotprofile" <<'EOF'
#!/usr/bin/env bash
echo garuda
EOF

echo "original configuration" \
    > "$test_repo/fixtures/example.conf"

echo 'fixtures/example.conf|.config/example.conf' \
    > "$test_repo/manifests/common.links"

touch "$test_repo/manifests/garuda.links"

# Create a local Git repository for backup metadata.
git -C "$test_repo" init -q

git -C "$test_repo" \
    -c user.name="Test User" \
    -c user.email="test@example.invalid" \
    commit --allow-empty -qm "Initialize test repository"

manager() {
    bash "$test_repo/bin/link-dotfiles" "$@"
}

backup() {
    bash "$test_repo/bin/dotbackup" "$@"
}

restore() {
    bash "$test_repo/bin/dotrestore" "$@"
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

expect_failure() {
    local expected="$1"
    shift

    local output

    if output="$("$@" 2>&1)"; then
        return 1
    fi

    [[ "$output" == *"$expected"* ]]
}

manager >/dev/null

echo "========================================"
echo "        DOTFILES RECOVERY TESTS"
echo "========================================"
echo

# Test 1: Backup dry run.
if backup --dry-run >/dev/null &&
   [[ ! -e "$backup_root" ]]; then
    report pass "Backup dry run is non-destructive"
else
    report fail "Backup dry run is non-destructive"
fi

# Test 2: Create snapshot.
backup >/dev/null

snapshot="$(find "$backup_root" -mindepth 1 \
    -maxdepth 1 -type d -printf '%f\n')"

saved="$backup_root/$snapshot/files/.config/example.conf"
source_file="$test_repo/fixtures/example.conf"
active="$HOME/.config/example.conf"

if [[ -f "$saved" && ! -L "$saved" ]] &&
   cmp -s "$saved" "$source_file"; then
    report pass "Independent snapshot created"
else
    report fail "Independent snapshot created"
fi

# Test 3: Verify checksum integrity.
if restore "$snapshot" --verify >/dev/null; then
    report pass "Snapshot integrity verified"
else
    report fail "Snapshot integrity verified"
fi

# Simulate a configuration change.
echo "modified configuration" > "$source_file"

# Test 4: Restoration preview.
if restore "$snapshot" .config/example.conf --dry-run >/dev/null &&
   grep -Fxq "modified configuration" "$source_file"; then
    report pass "Restore dry run preserves current contents"
else
    report fail "Restore dry run preserves current contents"
fi

# Test 5: Actual restoration.
if restore "$snapshot" .config/example.conf --apply >/dev/null &&
   grep -Fxq "original configuration" "$source_file"; then
    report pass "Original configuration restored"
else
    report fail "Original configuration restored"
fi

# Test 6: Symbolic link preservation.
if [[ -L "$active" ]] &&
   [[ "$(readlink -f "$active")" == "$source_file" ]]; then
    report pass "Symbolic link preserved"
else
    report fail "Symbolic link preserved"
fi

# Test 7: Automatic safety snapshot.
safety_found=false

for directory in "$backup_root"/*; do
    if [[ "$directory" != "$backup_root/$snapshot" ]] &&
       grep -Fxq "modified configuration" \
           "$directory/files/.config/example.conf"; then
        safety_found=true
    fi
done

if [[ "$safety_found" == true ]]; then
    report pass "Pre-restoration safety snapshot created"
else
    report fail "Pre-restoration safety snapshot created"
fi

# Test 8: Reject path traversal.
if expect_failure "Invalid configuration path" \
    restore "$snapshot" "../outside.conf" --apply; then
    report pass "Unsafe restoration path rejected"
else
    report fail "Unsafe restoration path rejected"
fi

# Test 9: Detect incomplete snapshot.
touch "$backup_root/$snapshot/.incomplete"

if expect_failure "Snapshot is incomplete" \
    restore "$snapshot" --verify; then
    report pass "Incomplete snapshot rejected"
else
    report fail "Incomplete snapshot rejected"
fi

rm "$backup_root/$snapshot/.incomplete"

# Test 10: Detect corrupted snapshot.
echo "corrupted contents" > "$saved"

if expect_failure "Snapshot integrity verification failed" \
    restore "$snapshot" .config/example.conf --apply &&
    grep -Fxq "original configuration" "$source_file"; then
    report pass "Corrupted snapshot rejected without modifying configuration"
else
    report fail "Corrupted snapshot rejected without modifying configuration"
fi

echo
echo "========================================"
echo "Passed: $passed"
echo "Failed: $failed"
echo "========================================"

exit "$((failed > 0))"

