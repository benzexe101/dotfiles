#!/usr/bin/env bash

set -euo pipefail

repo="$HOME/dev/dotfiles"
sandbox="$(mktemp -d)"

trap 'rm -rf -- "$sandbox"' EXIT

export HOME="$sandbox/home"

test_repo="$HOME/dev/dotfiles"
mock_bin="$sandbox/mock-bin"

mkdir -p "$test_repo/bin"
mkdir -p "$test_repo/lib"
mkdir -p "$test_repo/packages"
mkdir -p "$mock_bin"

cp "$repo/bin/dotpackages" "$test_repo/bin/"
cp "$repo/lib/dotfiles.sh" "$test_repo/lib/"

export PATH="$mock_bin:$PATH"
export MOCK_PROFILE=garuda
export MOCK_FAILURE=false

# Simulate machine detection.
cat > "$test_repo/bin/dotprofile" <<'EOF'
#!/usr/bin/env bash
echo "$MOCK_PROFILE"
EOF

# Simulate Pacman without accessing the real package database.
cat > "$mock_bin/pacman" <<'EOF'
#!/usr/bin/env bash

case "${1:-}" in
    -Qq)
        printf '%s\n' bash fish neovim yazi example-bin
        ;;
    -Qqen)
        printf '%s\n' yazi bash neovim fish
        ;;
    -Qqem)
        if [[ "$MOCK_FAILURE" == true ]]; then
            exit 1
        fi

        echo example-bin
        ;;
    *)
        echo "Unexpected Pacman operation" >&2
        exit 1
        ;;
esac
EOF

chmod +x "$mock_bin/pacman"

native="$test_repo/packages/garuda-native.txt"
foreign="$test_repo/packages/garuda-foreign.txt"

printf '%s\n' bash fish neovim yazi > "$native"
echo example-bin > "$foreign"

passed=0
failed=0

packages() {
    bash "$test_repo/bin/dotpackages" "$@"
}

report() {
    if [[ "$1" == pass ]]; then
        printf '[PASS] %s\n' "$2"
        ((passed+=1))
    else
        printf '[FAIL] %s\n' "$2"
        ((failed+=1))
    fi
}

echo "========================================"
echo "        DOTFILES PACKAGE TESTS"
echo "========================================"
echo

# Test 1: List inventories.
if output="$(packages --list)" &&
   [[ "$output" == *"Native packages: 4"* ]] &&
   [[ "$output" == *"Foreign packages: 1"* ]]; then
    report pass "Package inventory listing"
else
    report fail "Package inventory listing"
fi

# Test 2: All packages installed.
if output="$(packages --check)" &&
   [[ "$output" == *"Missing packages: 0"* ]]; then
    report pass "Installed packages detected"
else
    report fail "Installed packages detected"
fi

# Test 3: Missing package detection.
echo missing-package >> "$native"

if output="$(packages --check 2>&1)"; then
    report fail "Missing package detection"
elif [[ "$output" == *"missing-package"* ]]; then
    report pass "Missing package detection"
else
    report fail "Missing package detection"
fi

# Test 4: Export sorted inventories.
if packages --export >/dev/null &&
   LC_ALL=C sort -c "$native" &&
   [[ "$(wc -l < "$native")" -eq 4 ]] &&
   [[ "$(cat "$foreign")" == example-bin ]]; then
    report pass "Sorted package inventory export"
else
    report fail "Sorted package inventory export"
fi

# Test 5: Export failure preserves existing inventories.
cp "$native" "$sandbox/native-before"
cp "$foreign" "$sandbox/foreign-before"

export MOCK_FAILURE=true

if packages --export >/dev/null 2>&1; then
    report fail "Failed export preserves inventories"
elif cmp -s "$native" "$sandbox/native-before" &&
     cmp -s "$foreign" "$sandbox/foreign-before"; then
    report pass "Failed export preserves inventories"
else
    report fail "Failed export preserves inventories"
fi

export MOCK_FAILURE=false

# Test 6: Unsupported distribution.
export MOCK_PROFILE=asahi

if output="$(packages --check 2>&1)"; then
    report fail "Unsupported distribution rejected"
elif [[ "$output" == *"not supported"* ]]; then
    report pass "Unsupported distribution rejected"
else
    report fail "Unsupported distribution rejected"
fi

export MOCK_PROFILE=garuda

# Test 7: Missing inventory.
mv "$foreign" "$sandbox/foreign-saved"

if output="$(packages --check 2>&1)"; then
    report fail "Missing inventory rejected"
elif [[ "$output" == *"Missing foreign package inventory"* ]]; then
    report pass "Missing inventory rejected"
else
    report fail "Missing inventory rejected"
fi

mv "$sandbox/foreign-saved" "$foreign"

# Test 8: Invalid command.
if packages --invalid >/dev/null 2>&1; then
    report fail "Invalid operation rejected"
else
    report pass "Invalid operation rejected"
fi

echo
echo "========================================"
echo "Passed: $passed"
echo "Failed: $failed"
echo "========================================"

exit "$((failed > 0))"
