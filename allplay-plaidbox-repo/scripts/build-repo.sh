#!/bin/bash
# Rebuild & re-sign the local TeslaRepoIndex v2 static repo for your GitHub Pages URL.
# Usage:
#   GITHUB_USER=<your-github-name> bash scripts/build-repo.sh
# Optional:
#   REPO_NAME=<repo-name>   (default: current directory basename)
#   SIGN_KEY=<path>         (default: ~/plaidbox-keys/allplay-repo.key)
#   SDK_PATH=<path>         (default: auto-fetch official PlaidBox SDK)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

: "${GITHUB_USER:?Set GITHUB_USER to your GitHub username, e.g. GITHUB_USER=zhangsan bash scripts/build-repo.sh}"
REPO_NAME="${REPO_NAME:-$(basename "$ROOT")}"
SIGN_KEY="${SIGN_KEY:-$HOME/plaidbox-keys/allplay-repo.key}"
BASE_URL="https://${GITHUB_USER}.github.io/${REPO_NAME}"

[ -f "$SIGN_KEY" ] || { echo "Signing key not found: $SIGN_KEY" >&2; exit 1; }

if [ -n "${SDK_PATH:-}" ] && [ -f "$SDK_PATH" ]; then
    SDK="$SDK_PATH"
elif [ -f "$ROOT/sdk/tesla_app_sdk.py" ]; then
    SDK="$ROOT/sdk/tesla_app_sdk.py"
else
    TMP="$(mktemp -d)"
    trap 'rm -rf "$TMP"' EXIT
    curl -fsSL https://raw.githubusercontent.com/jiahao2333/PlaidBox/main/sdk/tesla_app_sdk.py -o "$TMP/tesla_app_sdk.py"
    SDK="$TMP/tesla_app_sdk.py"
fi

rm -rf pkgs public-repo
mkdir -p pkgs public-repo
export COPYFILE_DISABLE=1
for app_dir in apps/*; do
    [ -f "$app_dir/tpkg.json" ] || continue
    python3 "$SDK" pack "$app_dir" -o pkgs --sign-key "$SIGN_KEY"
done

python3 "$SDK" repo-build pkgs \
    -o public-repo \
    --repo-id "allplay-pages" \
    --repo-name "AllPlay 车友签名源" \
    --maintainer "$GITHUB_USER" \
    --base-url "$BASE_URL" \
    --sign-key "$SIGN_KEY"

if python3 "$SDK" repo-report public-repo/index.json -o public-repo/COMPATIBILITY.md 2>/dev/null; then
    :
fi
cp -f "$ROOT/_headers" public-repo/_headers 2>/dev/null || true

echo ""
echo "=== Local static repo ready: $ROOT/public-repo ==="
echo "=== Subscribe URL on car:   $BASE_URL/index.json ==="
echo "=== Public key fingerprint ==="
python3 "$SDK" pubkey-fp "$SIGN_KEY" 2>/dev/null || openssl pkey -in "$SIGN_KEY" -pubout -outform DER | openssl dgst -sha256
