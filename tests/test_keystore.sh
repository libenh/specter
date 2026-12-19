plan "keystore.sh — OMK-only detection, targets, trust fields and keybox"

bootstrap
source_libs
detect_keystore_manager
assert_eq "detect: no OMK -> none" "none" "$KSM"

bootstrap
source_libs
mk_module oh_my_keymint "OhMyKeymint"
mkdir -p "$OMK_DIR"
detect_keystore_manager
assert_eq "detect: OMK" "omk" "$KSM"
assert_eq "detect: TOML format" "toml" "$KSM_FORMAT"
assert_eq "detect: no per-app suffix modes" "0" "$KSM_PER_APP_MODES"

# The singleton guard must be inert: it must never disable OMK.
ksm_enforce_singleton
assert_file_not_exists "singleton: OMK remains enabled" "$MODULES_BASE/oh_my_keymint/disable"

# Scoop read/write preserves unrelated TOML configuration.
cat > "$OMK_INJECTOR" <<'EOF'
[main]
enable = true

scoop = [
  "android",
  "com.google.android.gms",
]
EOF
detect_keystore_manager
assert_contains "targets: read existing package" "$(ksm_read_targets)" "com.google.android.gms"
printf 'android\ncom.new.app!\ncom.other.app?\n' > "$TEST_ROOT/staging_targets.txt"
ksm_commit_targets "$TEST_ROOT/staging_targets.txt"
_out=$(cat "$OMK_INJECTOR")
assert_contains "targets: new package written" "$_out" '"com.new.app"'
assert_contains "targets: unrelated table kept" "$_out" "[main]"
assert_not_contains "targets: suffix removed" "$_out" "com.new.app!"

# Trust fields are updated in-place without dropping neighboring settings.
cat > "$OMK_CONFIG" <<'EOF'
log_level = "info"

[trust]
os_version = 17
security_patch = "auto"
vb_key = "old-key"
vb_hash = "old-hash"
EOF
ksm_set_security_patch "2026-12-05"
assert_eq "patch: OMK value read back" "2026-12-05" "$(ksm_get_security_patch)"
ksm_set_trust_field vb_key "new-key"
assert_eq "trust: vb_key updated" "new-key" "$(ksm_get_trust_field vb_key)"
assert_contains "trust: log level preserved" "$(cat "$OMK_CONFIG")" 'log_level = "info"'

# Keybox replacement keeps the destination inode and supports copy mode.
printf '<old/>\n' > "$OMK_KEYBOX"
printf '<AndroidAttestation/>\n' > "$TEST_ROOT/keybox.xml"
_inode=$(stat -c %i "$OMK_KEYBOX")
ksm_install_keybox "$TEST_ROOT/keybox.xml" copy
assert_contains "keybox: content replaced" "$(cat "$OMK_KEYBOX")" "<AndroidAttestation/>"
assert_file_exists "keybox: copy source retained" "$TEST_ROOT/keybox.xml"
assert_eq "keybox: destination inode preserved" "$_inode" "$(stat -c %i "$OMK_KEYBOX")"

done_testing
