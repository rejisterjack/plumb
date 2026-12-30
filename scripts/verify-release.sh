#!/usr/bin/env bash
# Execute exactly the checked-in candidate. Never source a developer .env.
set -euo pipefail
cd "$(dirname "$0")/.."
if (( $# > 1 )); then echo "Expected one mode" >&2; exit 2; fi
mode=${1:-quick}
case "$mode" in
  quick|full|release|performance|all) ;;
  *) echo "usage: $0 [quick|full|release|performance|all]" >&2; exit 2 ;;
esac
if [[ -n "$(git status --porcelain)" ]]; then
  echo "Commit or set aside changes before verifying HEAD." >&2
  exit 2
fi
sha=$(git rev-parse HEAD)
umask 077
report=$(mktemp -d "${TMPDIR:-/tmp}/plumb-verification.XXXXXXXX")
echo "Verification results in $report"
git clone --quiet --local . "$report/source"
cd "$report/source"
git checkout -q --detach "$sha"
git remote set-url origin https://github.com/rejisterjack/plumb.git
# Pass only toolchain configuration. Do not inherit service or database secrets.
exec env -i PATH="$PATH" HOME="$HOME" TMPDIR="${TMPDIR:-/tmp}" \
  LANG="${LANG:-C.UTF-8}" CI=1 NEXT_TELEMETRY_DISABLED=1 GOMAXPROCS=4 \
  bash -s "$mode" "$sha" "$report" <<'VERIFY'
set -euo pipefail
mode=$1 sha=$2 report=$3
touch "$report/steps.tsv"
finish() {
  rc=$?
  trap - EXIT
  set +e
  if [[ -n "${image:-}" ]]; then docker image rm "$image" >/dev/null || rc=1; fi
  python3 - "$mode" "$sha" "$report" "$rc" <<'RESULT'
import json, pathlib, sys
mode, commit, directory, code = sys.argv[1:]
root = pathlib.Path(directory)
steps = []
for line in (root / "steps.tsv").read_text().splitlines():
    name, elapsed, status = line.split("\t")
    steps.append(dict(name=name, seconds=int(elapsed), exit_code=int(status)))
if code == "0":
    import shutil
    try:
        shutil.rmtree(root / "source")
    except OSError as error:
        print(f"Could not clean temporary checkout: {error}", file=sys.stderr)
        code = "1"
        steps.append(dict(name="cleanup", seconds=0, exit_code=1))
result = dict(mode=mode, commit=commit, exit_code=int(code), steps=steps)
(root / "result.json").write_text(json.dumps(result, indent=2) + "\n")
print(root / "result.json")
sys.exit(int(code))
RESULT
  exit "$?"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
run() {
  local name=$1 start=$SECONDS rc=0
  shift
  echo "Running $name"
  "$@" </dev/null >"$report/$name.log" 2>&1 || rc=$?
  printf '%s\t%s\t%s\n' "$name" "$((SECONDS-start))" "$rc" >> "$report/steps.tsv"
  if ((rc != 0)); then tail -40 "$report/$name.log" >&2; exit "$rc"; fi
}
run workflows actionlint

if [[ "$mode" != performance ]]; then
  run modules go mod verify
  run tidy go mod tidy -diff
  run vet go vet ./...
  run unit go test -count=1 ./...
fi
if [[ "$mode" = full || "$mode" = all || "$mode" = release ]]; then
  run static staticcheck ./...
  run race go test -json -race -count=1 -coverpkg=./... -coverprofile="$report/coverage.out" ./...
  run check-skips python3 -c 'import json, sys
skipped = [e["Test"] for line in open(sys.argv[1]) if line.startswith("{")
           and (e := json.loads(line)).get("Action") == "skip" and "Test" in e]
if skipped:
    sys.exit("Skipped: " + ", ".join(skipped))' "$report/race.log"
  run coverage go tool cover -func="$report/coverage.out"
  run binary go build -o "$report/plumb" .
  image="plumb:verify-$$"
  run relay-image docker build -t "$image" .
  run relay-smoke python3 scripts/smoke.py "$report/plumb" "$image"
fi
if [[ "$mode" = release || "$mode" = all ]]; then
  run advisory govulncheck ./...
  run config goreleaser check
  run archives goreleaser release --snapshot --skip=publish
  (cd dist && shasum -a 256 -c checksums.txt)
  mv dist "$report/artifacts"
fi
if [[ "$mode" = performance || "$mode" = all ]]; then
  run benchmark go test -run "^$" -bench=. -benchmem -benchtime=500ms -count=3 ./internal/buffer
fi
VERIFY
