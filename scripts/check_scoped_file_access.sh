#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

REPORT_ONLY=false
if [[ "${1:-}" == "--report" ]]; then
  REPORT_ONLY=true
fi

if ! command -v rg >/dev/null 2>&1; then
  echo "error: ripgrep (rg) is required" >&2
  exit 2
fi

SCAN_DIRS=(lib audio_core/lib)

# Files that exclusively operate on app-private caches, databases, logs, temp
# staging, or platform-specific non-sandbox paths (Windows/Linux).
PRIVATE_IO_ALLOWLIST=(
  "audio_core/lib/src/app_log.dart"
  "audio_core/lib/src/stream_cache_manager.dart"
  "audio_core/lib/src/stream_cache_proxy.dart"
  "lib/player/audio/audio_handler.dart"
  "lib/player/audio/playback_session_manager.dart"
  "lib/player/audio/waveform_service.dart"
  "lib/player/library/artist_library.dart"
  "lib/player/lyrics/lyrics_ai_temp_files.dart"
  "lib/player/metadata/metadata_database.dart"
  "lib/player/metadata/metadata_drift_database.dart"
  "lib/player/metadata/theaudiodb_artist_service.dart"
  "lib/player/platform/"
  "lib/player/remote/proxy/remote_media_resolver.dart"
  "lib/player/remote/services/remote_folder_cover_service.dart"
  "lib/player/remote/services/smb_metadata_helper.dart"
  "lib/player/remote/services/webdav_metadata_helper.dart"
  "lib/pages/artist_detail_page.dart"
  "lib/pages/artists_tab.dart"
  "lib/pages/library_dashboard_view.dart"
  "lib/pages/remote/remote_folder_browser_page.dart"
  "lib/pages/settings/sections/about_section.dart"
  "lib/dialogs/song_tag_completion_widgets.dart"
  "lib/utils/device_info_utils.dart"
  "lib/utils/linux_mount_helper.dart"
  "lib/utils/startup_profiler.dart"
  "lib/widgets/artist_avatar.dart"
  "lib/widgets/remote_artwork_widget.dart"
)

# Files allowed to manage persistent scoped access leases directly.
LEASE_OWNER_ALLOWLIST=(
  "lib/player/scanner/scanner_service.dart"
  "lib/player/sharing/sharing_service.dart"
  "lib/player/audio/audio_service.dart"
  "audio_core/lib/src/audio_engine/rust_audio_engine.dart"
)

is_allowlisted() {
  local file="$1"
  shift
  for prefix in "$@"; do
    if [[ "$prefix" == */ ]]; then
      if [[ "$file" == "$prefix"* ]]; then
        return 0
      fi
    elif [[ "$file" == "$prefix" ]]; then
      return 0
    fi
  done
  return 1
}

bare_io_violations=0
lease_violations=0

echo "[check_scoped_file_access] Scanning ${SCAN_DIRS[*]}..."

# Rule 1: Bare dart:io File/Directory/FileSystemEntity/FileImage/Image.file
while IFS= read -r line; do
  [[ -z "$line" ]] && continue
  file="${line%%:*}"
  rest="${line#*:}"
  if is_allowlisted "$file" "${PRIVATE_IO_ALLOWLIST[@]}"; then
    continue
  fi
  if [[ "$rest" == *"// scoped_file_access: allow-private-io"* ]]; then
    continue
  fi
  # Skip pure comments
  content="${rest#*:}"
  trimmed="${content#"${content%%[![:space:]]*}"}"
  if [[ "$trimmed" == //* || "$trimmed" == \*/* || "$trimmed" == \** ]]; then
    continue
  fi
  echo "  [BARE_IO] $line"
  bare_io_violations=$((bare_io_violations + 1))
done < <(
  rg -n --no-heading \
    -g '!*.g.dart' \
    -g '!*.freezed.dart' \
    '(\bFile\(|\bDirectory\(|\bFileSystemEntity\.|\bFileImage\(|\bImage\.file\()' \
    "${SCAN_DIRS[@]}" || true
)

# Rule 2: Manual persistent lease APIs outside allowlisted lifecycle owners
while IFS= read -r line; do
  [[ -z "$line" ]] && continue
  file="${line%%:*}"
  rest="${line#*:}"
  if is_allowlisted "$file" "${LEASE_OWNER_ALLOWLIST[@]}"; then
    continue
  fi
  content="${rest#*:}"
  trimmed="${content#"${content%%[![:space:]]*}"}"
  if [[ "$trimmed" == //* || "$trimmed" == \*/* || "$trimmed" == \** ]]; then
    continue
  fi
  echo "  [LEASE_BOUNDARY] $line"
  lease_violations=$((lease_violations + 1))
done < <(
  rg -n --no-heading \
    -g '!*.g.dart' \
    -g '!*.freezed.dart' \
    'ScopedFileAccess\.(hold|holdExclusive|release|releaseHolder|syncHeldPaths|syncHolderPaths)\(' \
    "${SCAN_DIRS[@]}" || true
)

total=$((bare_io_violations + lease_violations))
echo "[check_scoped_file_access] Summary: bare_io=$bare_io_violations, lease_boundary=$lease_violations"

if [[ "$REPORT_ONLY" == "true" ]]; then
  exit 0
fi

if [[ "$total" -gt 0 ]]; then
  echo "[check_scoped_file_access] FAILED ($total violations)" >&2
  exit 1
fi

echo "[check_scoped_file_access] PASSED"
