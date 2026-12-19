plan "conflicts — generic passive module ownership"

bootstrap
source_libs
cp "$REPO_ROOT/src/config/conflicts.txt" "$CONFIG_DIR/conflicts.txt"
mk_module treat_wheel "TreatWheel"

# Passive conflicts default to module ownership when first detected.
resolve_conflicts
assert_eq "passive default: module owns prop_handler" "priority_module" "$(cfg_get conflict_treat_wheel "")"
_feature_should_run prop_handler && _run=run || _run=skip
assert_eq "module priority: claimed feature skipped" "skip" "$_run"

# Unrelated Specter features remain available.
_feature_should_run target && _run=run || _run=skip
assert_eq "unclaimed feature: target still runs" "run" "$_run"

# Giving ownership back to Specter re-enables the overlapping feature.
set_cfg conflict_treat_wheel priority_specter
_feature_should_run prop_handler && _run=run || _run=skip
assert_eq "Specter priority: feature runs" "run" "$_run"

_status=$(conflict_status_json)
assert_contains "status: passive conflict listed" "$_status" '"key":"treat_wheel"'
assert_contains "status: Specter ownership reported" "$_status" '"prioritySpecter":true'

done_testing
