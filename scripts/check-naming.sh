#!/usr/bin/env bash
# Naming gate: third-party names that must not appear in this repository.
#
#   ./scripts/check-naming.sh            # every tracked file
#   ./scripts/check-naming.sh --stdin    # text on stdin (a PR title and body, commit messages)
#   --require                            # fail (instead of skipping) when no term list is configured
#
# Two lists of extended, case-insensitive regular expressions.
#
# PRODUCTS — upstream products, coding assistants, commercial AI or cloud vendors and commercial
# terminology servers. Never named anywhere, in any file.
#
# ORGANISATIONS — the national bodies and customers whose services Forge wraps. Their published
# identifiers stay as they are: canonical and system URLs and bare host names are removed from each
# line before matching. So is data published by those bodies and vendored verbatim (CDA samples,
# schemas, stylesheets and Schematron, the X-Road wire and conformance resources, the IG built from
# them). Hand-written prose says "the national health IT centre" and "the health insurance fund".
#
# The lists themselves are not in this repository (publishing them would name what they hide).
# They come from, in order:
#   1. the environment: FORGE_NAMING_PRODUCTS and FORGE_NAMING_ORGANISATIONS (CI: repository secrets);
#   2. a file, FORGE_NAMING_TERMS_FILE or ~/.config/forge/naming-terms, holding the two lines
#        PRODUCTS=<regex>
#        ORGANISATIONS=<regex>
# A word boundary is written (^|[^a-z]) before and ([^a-z]|$) after the term.
set -euo pipefail

cd "$(dirname "$0")/.."

REQUIRE=no
MODE=files
for arg in "$@"; do
  case "$arg" in
    -h|--help) sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    --stdin) MODE=stdin ;;
    --require) REQUIRE=yes ;;
    *) echo "unknown argument: $arg (try --help)" >&2; exit 2 ;;
  esac
done

PRODUCTS="${FORGE_NAMING_PRODUCTS:-}"
ORGANISATIONS="${FORGE_NAMING_ORGANISATIONS:-}"
TERMS_FILE="${FORGE_NAMING_TERMS_FILE:-$HOME/.config/forge/naming-terms}"
if [ -z "$PRODUCTS" ] && [ -z "$ORGANISATIONS" ] && [ -f "$TERMS_FILE" ]; then
  PRODUCTS=$(sed -n 's/^PRODUCTS=//p' "$TERMS_FILE" | head -n1)
  ORGANISATIONS=$(sed -n 's/^ORGANISATIONS=//p' "$TERMS_FILE" | head -n1)
fi
if [ -z "$PRODUCTS" ] || [ -z "$ORGANISATIONS" ]; then
  if [ "$REQUIRE" = yes ]; then
    echo "naming gate: no term list configured (FORGE_NAMING_PRODUCTS / FORGE_NAMING_ORGANISATIONS or $TERMS_FILE)" >&2
    exit 1
  fi
  # Read the input anyway: exiting with it unread kills the writer with SIGPIPE, and a caller
  # running under `set -o pipefail` (ci.yml) would then fail on a gate that chose to skip.
  [ "$MODE" = stdin ] && cat > /dev/null
  echo "naming gate: no term list configured — skipped"
  exit 0
fi

# Published data, vendored verbatim: exempt from ORGANISATIONS (never from PRODUCTS).
# forge-ee holds what were forge-cda, forge-exchange and the forge-xroad-* registry modules, so the
# exemptions name the package directories those modules' resources had: the CDA schemas and samples
# (org/helex/forge/cda/), and the registry wire conformance (org/helex/forge/xroad/*), exactly as
# before; the exchange conformance and the other test resources stay checked, as they were.
PUBLISHED_DATA=(
  ':!forge-ee/src/main/resources/org/helex/forge/cda/'
  ':!forge-ee/src/test/resources/org/helex/forge/cda/'
  ':!forge-ee-xsl/src/main/resources/org/helex/forge/cda/xsl/[0-9]*'
  ':!forge-ee-xsl/src/test/resources/'
  ':!forge-ig/input/'
  ':!forge-ig/generated/'
  ':!forge-ig/wire/*.wsdl'
  ':!forge-ig/wire/*/overrides.json'
  ':!forge-ee/src/main/resources/org/helex/forge/xroad/*'
)

# grep-style lines `path:line:text` in, the ones whose text still names an organisation out. URLs
# and host names (also regex-escaped ones, `host\\.ee`) are removed first, so identifiers never match.
organisations_in() {
  perl -ne '
    my ($p, $n, $t) = /^([^:]*):(\d+):(.*)$/s ? ($1, $2, $3) : ("", "", $_);
    my $s = $t;
    $s =~ s{https?://\S+}{}gi;
    $s =~ s{[a-z0-9-]+(?:\\{0,2}\.[a-z0-9-]+)*\\{0,2}\.ee\b\S*}{}gi;
    print if $s =~ /'"$ORGANISATIONS"'/i;
  '
}

if [ "$MODE" = stdin ]; then
  text=$(cat)
  hits=$( { printf '%s\n' "$text" | grep -nEi "$PRODUCTS" || true; }
          { printf '%s\n' "$text" | organisations_in || true; } )
  if [ -n "$hits" ]; then
    echo "prohibited third-party names in the text:" >&2
    echo "$hits" >&2
    exit 1
  fi
  echo "naming gate (text): clean"
  exit 0
fi

# The national stylesheet sets, vendored byte for byte (forge-ee-xsl): exempt from PRODUCTS too, and only them. Their
# dental stylesheets embed JPEGs as base64, whose letters can happen to spell a listed name; there is no prose in them
# to name anything.
VENDORED_STYLESHEETS=(':!forge-ee-xsl/src/main/resources/org/helex/forge/cda/xsl/[0-9]*')
hits=$( { git ls-files | grep -Ei "$PRODUCTS" | sed 's/$/: (file name)/' || true; }
        { git grep -nIEi "$PRODUCTS" -- . ':!scripts/check-naming.sh' "${VENDORED_STYLESHEETS[@]}" || true; }
        { git grep -nIEi "$ORGANISATIONS" -- . ':!scripts/check-naming.sh' "${PUBLISHED_DATA[@]}" \
            | organisations_in || true; } )
if [ -n "$hits" ]; then
  echo "prohibited third-party names found:" >&2
  echo "$hits" >&2
  exit 1
fi
echo "naming gate: clean"
