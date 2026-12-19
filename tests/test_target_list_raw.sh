plan "OMK target management — list, set, overwrite and merge"

bootstrap
source_libs
mk_module oh_my_keymint "OhMyKeymint"
mkdir -p "$OMK_DIR"
cat > "$OMK_INJECTOR" << 'EOF'
[main]
enable = true

scoop = [
  "com.omk.app",
  "com.google.android.gms",
]
EOF
detect_keystore_manager

_out=$(run_feature target.sh --list-raw)
assert_contains "list-raw: reads OMK scoop" "$_out" "com.google.android.gms"
assert_contains "list-raw: preserves existing app" "$_out" "com.omk.app"
assert_not_contains "list-raw: no legacy target suffix" "$_out" "com.omk.app!"

_staging="$TEST_ROOT/staging.txt"
printf 'com.new.app?\ncom.google.android.gms\nnot a package\n' > "$_staging"
run_feature target.sh --set "$_staging" >/dev/null
_rc=$?
assert_exit_code "set: commits successfully" 0 "$_rc"
_cfg=$(cat "$OMK_INJECTOR")
assert_contains "set: new app committed" "$_cfg" "com.new.app"
assert_not_contains "set: suffix stripped" "$_cfg" "com.new.app?"
assert_contains "set: mandatory GMS kept" "$_cfg" "com.google.android.gms"
assert_not_contains "set: unselected OMK entry dropped" "$_cfg" "com.omk.app"
assert_not_contains "set: invalid package dropped" "$_cfg" "not a package"
assert_file_not_exists "set: staging consumed" "$_staging"

# Overwrite mode must keep mandatory targets and installed packages.
_out=$(run_feature target.sh)
assert_contains "overwrite: mode announced" "$_out" "Mode: overwrite"
_cfg=$(cat "$OMK_INJECTOR")
assert_contains "overwrite: fixed target" "$_cfg" "com.google.android.gms"
assert_contains "overwrite: package manager target" "$_cfg" "com.dpejoh.specter"
assert_not_contains "overwrite: no empty output" "$_out" "Wrote 0 entries"

# Merge mode keeps existing scoop entries and adds newly discovered packages.
cat > "$OMK_INJECTOR" << 'EOF'
[main]
enable = true
scoop = [
  "com.existing.app",
]
EOF
_out=$(run_feature target.sh --merge)
_rc=$?
assert_exit_code "merge: commits successfully" 0 "$_rc"
assert_contains "merge: mode announced" "$_out" "Mode: merge"
_cfg=$(cat "$OMK_INJECTOR")
assert_contains "merge: existing kept" "$_cfg" "com.existing.app"
assert_contains "merge: fixed target added" "$_cfg" "com.google.android.gms"
assert_contains "merge: app added" "$_cfg" "com.dpejoh.specter"

done_testing
