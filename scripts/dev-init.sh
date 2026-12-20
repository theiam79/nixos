usage() {
  echo "Usage: dev-init [rust|python|java]... [--exact]"
  echo "  --exact  use the .NET SDK version named in global.json, downloading it if needed"
  echo ".NET is installed system-wide and needs no setup otherwise."
}

exact=0
langs=()
for arg in "$@"; do
  case "$arg" in
    dotnet) ;;
    rust | python | java) langs+=("$arg") ;;
    --exact) exact=1 ;;
    -h | --help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 1 ;;
  esac
done

if [ ${#langs[@]} -eq 0 ] && [ "$exact" = 0 ]; then
  usage >&2
  exit 1
fi
if [ -e .envrc ]; then
  echo ".envrc already exists here. Edit it, then run: direnv allow" >&2
  exit 1
fi

global_json=$PWD/global.json
while [ ! -f "$global_json" ] && [ "$global_json" != /global.json ]; do
  global_json=$(dirname "$(dirname "$global_json")")/global.json
  global_json=${global_json/#\/\//\/}
done

if [ "$exact" = 1 ]; then
  if [ ! -f "$global_json" ]; then
    echo "--exact needs a global.json here or in a parent folder" >&2
    exit 1
  fi
  wanted=$(tr -d '\n' < "$global_json" | grep -oP '"version"\s*:\s*"\K[^"]+' | head -n1) || true
  if [ -z "$wanted" ]; then
    echo "global.json does not name an SDK version" >&2
    exit 1
  fi
  sdks="$HOME/.local/share/dotnet-sdks"
  installer=$(mktemp)
  trap 'rm -f "$installer"' EXIT
  curl -fsSL https://dot.net/v1/dotnet-install.sh -o "$installer"
  bash "$installer" --version "$wanted" --install-dir "$sdks" --no-path
fi

{
  if [ ${#langs[@]} -gt 0 ]; then
    shell=$(printf '%s\n' "${langs[@]}" | sort -u | paste -sd-)
    # shellcheck disable=SC2016
    echo 'watch_file "$HOME/nixos/modules/dev-shells.nix"'
    printf 'use flake "%s#%s"\n' "\$HOME/nixos" "$shell"
  fi
  if [ "$exact" = 1 ]; then
    # shellcheck disable=SC2016
    printf '%s\n' 'export DOTNET_ROOT="$HOME/.local/share/dotnet-sdks"' 'PATH_add "$DOTNET_ROOT"'
  fi
} > .envrc

if exclude=$(git rev-parse --git-path info/exclude 2>/dev/null); then
  mkdir -p "$(dirname "$exclude")"
  pattern="/$(git rev-parse --show-prefix).envrc"
  grep -qxF "$pattern" "$exclude" 2>/dev/null || echo "$pattern" >> "$exclude"
fi

direnv allow .
echo "Loading (the first time downloads the tools)..."
if ! direnv exec . true; then
  rm -f .envrc
  echo "Loading failed, so .envrc was removed. Fix the problem and try again." >&2
  exit 1
fi

if [ "$exact" = 1 ]; then
  echo "Using .NET SDK $(direnv exec . dotnet --version)"
fi
echo "Ready. The tools load whenever you enter this folder."
