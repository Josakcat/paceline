#!/bin/zsh
# Builds paceline-core (the shared Rust core, https://github.com/Josakcat/paceline-core) and copies it in:
#   Frameworks/paceline_coreFFI.xcframework        universal static lib (not committed: .gitignore)
#   Sources/PacelineCore/paceline_core.swift       UniFFI's Swift binding (committed)
#   Sources/Paceline/SelfTestCoreFixtures.swift    its claude-usage fixtures, for --selftest (committed)
#
#   scripts/sync-core.sh [paceline-core folder]
#
# Which core:
#   - a folder given as the argument or in PACELINE_CORE, or ../paceline-core next to this repo:
#     used as it is (working on the core), and the two Swift files above are rewritten;
#   - otherwise the tag in CORE_REF, cloned from ${PACELINE_CORE_REPO:-https://github.com/Josakcat/paceline-core.git}
#     into .build/paceline-core. Its binding and fixtures must match the committed ones, or it stops.
# Cargo builds into ~/Library/Developer/Paceline/core-target (out of iCloud Desktop) unless CARGO_TARGET_DIR is set.
# build-app.sh runs it when Frameworks/ has no xcframework yet.
set -euo pipefail
SRC="${0:A:h:h}"
REF="$(tr -d '[:space:]' < "$SRC/CORE_REF")"
REPO="${PACELINE_CORE_REPO:-https://github.com/Josakcat/paceline-core.git}"
die() { print -u2 "sync-core: $*"; exit 1 }

export PATH="$HOME/.cargo/bin:/opt/homebrew/opt/rustup/bin:$PATH"
if ! command -v cargo >/dev/null; then
  die "Rust isn't installed. Paceline's core is written in Rust. Install it with rustup, then run this again:
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
    rustup target add aarch64-apple-darwin x86_64-apple-darwin
  (or: brew install rustup && rustup-init)"
fi
if command -v rustup >/dev/null; then
  installed="$(rustup target list --installed 2>/dev/null || true)"
  for t in aarch64-apple-darwin x86_64-apple-darwin; do
    [[ $installed == *$t* ]] || die "Rust has no $t target. Add both with:
    rustup target add aarch64-apple-darwin x86_64-apple-darwin"
  done
fi

CORE="${1:-${PACELINE_CORE:-}}"
[[ -z $CORE && -d "${SRC:h}/paceline-core" ]] && CORE="${SRC:h}/paceline-core"
if [[ -n $CORE ]]; then
  PINNED=0
  CORE="${CORE:A}"
  [[ -x "$CORE/scripts/build-mac.sh" ]] || die "no paceline-core at $CORE"
  at="$(git -C "$CORE" describe --tags --always 2>/dev/null || true)"
  [[ $at == "$REF" ]] || print "sync-core: note: $CORE is at ${at:-?}, CORE_REF says $REF"
else
  PINNED=1
  CORE="$SRC/.build/paceline-core"
  if [[ -d $CORE/.git && "$(git -C "$CORE" describe --tags --exact-match 2>/dev/null || true)" == "$REF" \
        && -z "$(git -C "$CORE" status --porcelain --untracked-files=no)" ]]; then
    print "sync-core: paceline-core $REF already in .build/paceline-core"
  else
    rm -rf "$CORE"
    mkdir -p "${CORE:h}"
    print "sync-core: fetching paceline-core $REF from $REPO"
    # (git warns "is not a commit!" when it shallow-clones an annotated tag; it's harmless.)
    git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$REF" "$REPO" "$CORE" \
      2> >(grep -v 'is not a commit!' >&2) || die "couldn't fetch paceline-core $REF from $REPO (no network? set PACELINE_CORE_REPO, or put paceline-core next to this repo)"
  fi
fi

export CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$HOME/Library/Developer/Paceline/core-target}"
export PACELINE_CORE_OUT="${PACELINE_CORE_OUT:-$CARGO_TARGET_DIR/mac}"
OUT="$PACELINE_CORE_OUT"
# Panic locations name source files: keep home paths (cargo registry, rustup) out of the app.
export RUSTFLAGS="${RUSTFLAGS:-} --remap-path-prefix=$HOME=~ --remap-path-prefix=$CORE=paceline-core"
"$CORE/scripts/build-mac.sh"

COMMIT="$(git -C "$CORE" describe --tags --always)"
[[ -z "$(git -C "$CORE" status --porcelain -- src Cargo.toml Cargo.lock fixtures)" ]] || COMMIT="$COMMIT+local changes"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
{
  print "// From paceline-core $COMMIT (uniffi =0.32.2), copied by scripts/sync-core.sh. Don't edit: run the script again."
  cat "$OUT/swift/paceline_core.swift"
} > "$TMP/paceline_core.swift"

# The fixtures as Swift raw strings (the app bundle has no SwiftPM resources).
FIX="$CORE/fixtures/claude-usage"
{
  print "// From paceline-core $COMMIT fixtures/claude-usage, copied by scripts/sync-core.sh. Don't edit: run the script again."
  print "// Each: name, the .jsonl lines (split on \\\\n, minus the empty one after the last newline), the .expected.json."
  print ""
  print "extension SelfTest {"
  print "    static let coreFixtures: [(name: String, jsonl: String, expected: String)] = ["
  for f in "$FIX"/*.jsonl(N); do
    name="${f:t:r}"
    for part in "$f" "$FIX/$name.expected.json"; do
      if grep -q '"""#' "$part" || grep -q $'\r' "$part"; then die "$part can't be a raw string"; fi
    done
    print "        (\"$name\", #\"\"\""
    cat "$f"
    print "\"\"\"#, #\"\"\""
    cat "$FIX/$name.expected.json"
    print "\"\"\"#),"
  done
  print "    ]"
  print "}"
} > "$TMP/SelfTestCoreFixtures.swift"

BINDING="$SRC/Sources/PacelineCore/paceline_core.swift"
FIXTURES="$SRC/Sources/Paceline/SelfTestCoreFixtures.swift"
if (( PINNED )); then
  # Line 1 only names the core's commit; everything after it must be the same.
  for pair in "$TMP/paceline_core.swift:$BINDING" "$TMP/SelfTestCoreFixtures.swift:$FIXTURES"; do
    new="${pair%%:*}" old="${pair#*:}"
    if [[ ! -f $old ]] || ! cmp -s <(tail -n +2 "$new") <(tail -n +2 "$old"); then
      die "paceline-core $REF makes a different ${old#$SRC/} than the one in this repo.
  CORE_REF and the committed Swift files are out of step, so nothing was copied.
  To move to $REF: put paceline-core (at $REF) next to this repo, run scripts/sync-core.sh, and commit the changed files.
  Otherwise set CORE_REF back to the tag those files came from (see their first line)."
    fi
  done
else
  mkdir -p "${BINDING:h}"
  cp "$TMP/paceline_core.swift" "$BINDING"
  cp "$TMP/SelfTestCoreFixtures.swift" "$FIXTURES"
fi

mkdir -p "$SRC/Frameworks"
rm -rf "$SRC/Frameworks/paceline_coreFFI.xcframework"
cp -R "$OUT/paceline_coreFFI.xcframework" "$SRC/Frameworks/"
print "$COMMIT" > "$SRC/Frameworks/paceline-core-commit.txt"

if (( PINNED )); then
  print "sync-core: paceline-core $COMMIT → Frameworks/ (binding and fixtures match the committed ones)"
else
  print "sync-core: paceline-core $COMMIT → Frameworks/, Sources/PacelineCore/, SelfTestCoreFixtures.swift"
fi
