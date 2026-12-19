# shellcheck shell=sh
# OMK-only keystore integration.

detect_keystore_manager() {
  if module_enabled "${OMK_MODULE##*/}" >/dev/null; then
    KSM=omk
    KSM_NAME="OhMyKeymint"
    KSM_DIR="$OMK_DIR"
    KSM_KEYBOX="$OMK_KEYBOX"
    KSM_TARGETS="$OMK_INJECTOR"
    KSM_CONFIG="$OMK_CONFIG"
    KSM_FORMAT="toml"
    KSM_PER_APP_MODES=0
  else
    KSM=none
    KSM_NAME=""
    KSM_DIR=""
    KSM_KEYBOX=""
    KSM_TARGETS=""
    KSM_CONFIG=""
    KSM_FORMAT=""
    KSM_PER_APP_MODES=0
  fi
  export KSM KSM_NAME KSM_DIR KSM_KEYBOX KSM_TARGETS KSM_CONFIG KSM_FORMAT KSM_PER_APP_MODES
}

# Keystore selection never disables or modifies OMK.
ksm_enforce_singleton() { return 0; }

ksm_available() {
  [ "$KSM" = omk ] && [ -d "$KSM_DIR" ]
}

ksm_reload() {
  [ "$KSM" = omk ] || return 0
  mkdir -p "$OMK_RESTART_DIR" 2>/dev/null || true
  touch "$OMK_RESTART_DIR/restart.keymint" 2>/dev/null
}

ksm_reload_injector() {
  [ "$KSM" = omk ] || return 0
  mkdir -p "$OMK_RESTART_DIR" 2>/dev/null || true
  touch "$OMK_RESTART_DIR/restart.injector" 2>/dev/null
}

_ksm_wait_file() {
  _kwf_file="$1" _kwf_timeout="${2:-10}" _kwf_elapsed=0
  while [ ! -f "$_kwf_file" ]; do
    [ "$_kwf_elapsed" -lt "$_kwf_timeout" ] || {
      unset _kwf_file _kwf_timeout _kwf_elapsed
      return 1
    }
    sleep 1
    _kwf_elapsed=$((_kwf_elapsed + 1))
  done
  unset _kwf_file _kwf_timeout _kwf_elapsed
}

_ksm_inplace_from() {
  _kif_src="$1" _kif_dst="$2"
  [ -f "$_kif_dst" ] || { unset _kif_src _kif_dst; return 1; }
  cat "$_kif_src" > "$_kif_dst" || { unset _kif_src _kif_dst; return 1; }
  unset _kif_src _kif_dst
}

_ksm_filter_pkgs() {
  awk '
    {
      sub(/\r$/, "", $0)
      if ($0 == "") next
      base = $0
      sub(/[!?]$/, "", base)
      if (base !~ /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)*$/) next
      print
    }
  '
}

ksm_read_targets() {
  [ "$KSM" = omk ] || return 0
  _toml_read_scoop "$KSM_TARGETS" | _ksm_filter_pkgs
}

ksm_read_targets_raw() { ksm_read_targets; }

ksm_lock_targets() {
  mkdir -p "$SPECTER_DIR/.lock" || return 1
  _klt="$SPECTER_DIR/.lock/targets"
  _klt_n=0
  while ! ln -s "$$" "$_klt" 2>/dev/null; do
    _klt_pid=$(readlink "$_klt" 2>/dev/null || true)
    if [ -n "$_klt_pid" ] && [ -d "/proc/$_klt_pid" ]; then
      _klt_cmd=""
      # shellcheck disable=SC2002
      [ -f "/proc/$_klt_pid/cmdline" ] &&
        _klt_cmd=$(cat "/proc/$_klt_pid/cmdline" 2>/dev/null | tr '\0' ' ' || echo "")
      case "$_klt_cmd" in
        *target.sh*) ;;
        *)
          rm -rf "$_klt"
          continue
          ;;
      esac
      _klt_n=$((_klt_n + 1))
      [ "$_klt_n" -ge 15 ] && {
        log_w "KSM" "timed out waiting for target lock (pid $_klt_pid)"
        unset _klt _klt_n _klt_pid _klt_cmd
        return 1
      }
      sleep 1
      continue
    fi
    rm -rf "$_klt"
  done
  unset _klt _klt_n _klt_pid _klt_cmd
}


ksm_commit_targets() {
  [ "$KSM" = omk ] || return 1
  _kct_src="$1"
  _kct_tmp="${KSM_TARGETS}.pkgs.$$"
  awk '
    {
      sub(/\r$/, "", $0)
      if ($0 == "" || $0 ~ /^\[/) next
      sub(/[!?]$/, "", $0)
      if ($0 ~ /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)*$/) print
    }
  ' "$_kct_src" > "$_kct_tmp" || { rm -f "$_kct_tmp"; unset _kct_src _kct_tmp; return 1; }
  _toml_write_scoop "$KSM_TARGETS" < "$_kct_tmp"
  _kct_rc=$?
  rm -f "$_kct_tmp"
  unset _kct_src _kct_tmp
  return "$_kct_rc"
}

ksm_commit_targets_merge() { ksm_commit_targets "$1"; }

ksm_get_security_patch() {
  [ "$KSM" = omk ] && [ -f "$KSM_CONFIG" ] || return 1
  _toml_get_trust_key "$KSM_CONFIG" security_patch
}

ksm_set_security_patch() {
  [ "$KSM" = omk ] || return 1
  _ksp_date="$1"
  _ksm_wait_file "$KSM_CONFIG" 10 || {
    log_w "KSM" "OMK config.toml not available yet, skip security patch"
    unset _ksp_date
    return 1
  }
  _toml_set_trust_key "$KSM_CONFIG" security_patch "\"$_ksp_date\"" || {
    unset _ksp_date
    return 1
  }
  unset _ksp_date
}

ksm_get_mode() { printf ''; }
ksm_set_mode() { return 1; }

ksm_get_trust_field() {
  [ "$KSM" = omk ] || return 1
  _toml_get_trust_key "$KSM_CONFIG" "$1"
}

ksm_set_trust_field() {
  [ "$KSM" = omk ] || return 1
  _kst_key="$1" _kst_val="$2"
  _ksm_wait_file "$KSM_CONFIG" 10 || {
    log_w "KSM" "OMK config.toml not available yet, skip trust field"
    unset _kst_key _kst_val
    return 1
  }
  case "$_kst_key" in
    os_version)
      [ "$_kst_val" = auto ] && _kst_val='"auto"'
      _toml_set_trust_key "$KSM_CONFIG" os_version "$_kst_val" || { unset _kst_key _kst_val; return 1; }
      ;;
    vb_key|vb_hash)
      _toml_set_trust_key "$KSM_CONFIG" "$_kst_key" "\"$_kst_val\"" || { unset _kst_key _kst_val; return 1; }
      ;;
    *)
      unset _kst_key _kst_val
      return 1
      ;;
  esac
  ksm_reload
  unset _kst_key _kst_val
}

# MODE "copy" keeps SRC; default "move" consumes it.
ksm_install_keybox() {
  [ "$KSM" = omk ] || return 1
  _kik_src="$1" _kik_mode="${2:-move}"
  _ksm_inplace_from "$_kik_src" "$KSM_KEYBOX" || {
    unset _kik_src _kik_mode
    return 1
  }
  [ "$_kik_mode" = copy ] || rm -f "$_kik_src"
  unset _kik_src _kik_mode
}
