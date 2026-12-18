#!/usr/bin/env python3
"""Windows E2E integration test for Vynody using pywinauto (UIA backend).

Exercises:
1. Launching Vynody (from an Inno Setup installer or an existing exe).
2. Dismissing first-launch onboarding if shown.
3. Opening Desktop Lyrics.
4. Opening the Play Queue drawer and detaching the Standalone Queue Window.
5. Opening the Root Directory dialog -> native Windows folder picker (#32770),
   dwelling in multiple directories, then selecting a generated music folder.
6. Saving & scanning, opening the folder, and playing a generated WAV track.
7. Asserting process health, absence of crash dialogs/fatal logs, and clean exit.
"""

from __future__ import annotations

import argparse
import ctypes
import math
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import time
import wave
from pathlib import Path
from typing import Any, Iterable, Optional


DEFAULT_INSTALL_DIR = r"C:\VynodySmokeTest"
DEFAULT_EXE_PATH = Path("build/windows/x64/runner/Release/Vynody.exe")
DEFAULT_ARTIFACTS_DIR = Path("build/windows/e2e_artifacts")

FATAL_LOG_MARKERS = (
    "Unhandled Exception:",
    "FATAL",
    "EXCEPTION_ACCESS_VIOLATION",
    "Null check operator used on a null value",
)

# Timeouts (seconds)
WINDOW_WAIT_TIMEOUT = 30.0
DIALOG_WAIT_TIMEOUT = 15.0
CONTROL_WAIT_TIMEOUT = 15.0
SCAN_WAIT_TIMEOUT = 25.0


class E2EError(RuntimeError):
    """Raised when an E2E assertion or UI step fails."""


def log_step(msg: str) -> None:
    ts = time.strftime("%H:%M:%S")
    print(f"[E2E {ts}] {msg}", flush=True)


def generate_wav_file(path: Path, freq_hz: float, duration_sec: float = 5.0) -> None:
    """Create a valid 44.1kHz 16-bit stereo PCM WAV file using stdlib only."""
    sample_rate = 44100
    num_channels = 2
    sample_width = 2
    num_frames = int(sample_rate * duration_sec)
    amplitude = 2000  # quiet tone (~ -24 dBFS)

    frames = bytearray()
    two_pi_f = 2.0 * math.pi * freq_hz / sample_rate
    for i in range(num_frames):
        val = int(amplitude * math.sin(two_pi_f * i))
        frames.extend(struct.pack("<hh", val, val))

    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(num_channels)
        wf.setsampwidth(sample_width)
        wf.setframerate(sample_rate)
        wf.writeframes(bytes(frames))


def create_test_fixtures(base_dir: Path) -> dict[str, Path]:
    """Create sibling directories for navigation and a music folder with WAVs."""
    nav_alpha = base_dir / "nav_alpha"
    nav_beta = base_dir / "nav_beta"
    nav_beta_sub = nav_beta / "nested_sub"
    nav_gamma = base_dir / "nav_gamma"
    music_dir = base_dir / f"e2e_music_folder_{os.getpid()}"

    for directory in (nav_alpha, nav_beta, nav_beta_sub, nav_gamma, music_dir):
        directory.mkdir(parents=True, exist_ok=True)

    (nav_alpha / "readme.txt").write_text(
        "Vynody Windows E2E directory navigation fixture.\n", encoding="utf-8"
    )

    generate_wav_file(music_dir / "e2e_track_01.wav", freq_hz=440.0, duration_sec=5.0)
    generate_wav_file(music_dir / "e2e_track_02.wav", freq_hz=523.25, duration_sec=5.0)

    return {
        "base": base_dir,
        "nav_alpha": nav_alpha,
        "nav_beta": nav_beta,
        "nav_beta_sub": nav_beta_sub,
        "nav_gamma": nav_gamma,
        "music_dir": music_dir,
    }


def list_vynody_pids() -> set[int]:
    """Return all running Vynody.exe PIDs via tasklist."""
    try:
        res = subprocess.run(
            ["tasklist", "/FI", "IMAGENAME eq Vynody.exe", "/FO", "CSV", "/NH"],
            capture_output=True,
            check=False,
        )
        stdout = res.stdout.decode("mbcs", errors="replace")
        pids: set[int] = set()
        for line in stdout.splitlines():
            line = line.strip()
            if not line or line.startswith("INFO:"):
                continue
            parts = [p.strip('"') for p in line.split('","')]
            if len(parts) >= 2 and parts[0].lower() == "vynody.exe":
                try:
                    pids.add(int(parts[1]))
                except ValueError:
                    pass
        return pids
    except Exception:
        return set()


def kill_vynody_processes(pids: Optional[Iterable[int]] = None) -> None:
    """Force-terminate Vynody.exe processes."""
    if pids is not None:
        for pid in list(pids):
            subprocess.run(
                ["taskkill", "/F", "/T", "/PID", str(pid)],
                capture_output=True,
                check=False,
            )
    else:
        subprocess.run(
            ["taskkill", "/F", "/T", "/IM", "Vynody.exe"],
            capture_output=True,
            check=False,
        )


def find_log_files() -> dict[str, list[Path]]:
    """Locate existing vynody.log and runner-launch.log files."""
    appdata = Path(os.environ.get("APPDATA", ""))
    local_appdata = Path(os.environ.get("LOCALAPPDATA", ""))

    vynody_logs: list[Path] = []
    if appdata.is_dir():
        for pattern in ("Vynody/*/logs/vynody.log", "*/*/logs/vynody.log", "Vynody/logs/vynody.log"):
            for p in appdata.glob(pattern):
                if p.is_file() and p not in vynody_logs:
                    vynody_logs.append(p)

    runner_logs: list[Path] = []
    if local_appdata.is_dir():
        candidate = local_appdata / "Vynody" / "logs" / "runner-launch.log"
        if candidate.is_file():
            runner_logs.append(candidate)

    return {"vynody": vynody_logs, "runner": runner_logs}


def record_log_offsets() -> dict[Path, int]:
    offsets: dict[Path, int] = {}
    found = find_log_files()
    for p in found["vynody"] + found["runner"]:
        try:
            offsets[p] = p.stat().st_size
        except OSError:
            offsets[p] = 0
    return offsets


def read_appended_logs(offsets: dict[Path, int]) -> dict[str, str]:
    """Read newly written content from vynody.log and runner-launch.log."""
    found = find_log_files()
    result: dict[str, str] = {"vynody": "", "runner": ""}

    for key in ("vynody", "runner"):
        chunks: list[str] = []
        for path in found[key]:
            start = offsets.get(path, 0)
            try:
                raw = path.read_bytes()
                if start <= len(raw):
                    text = raw[start:].decode("utf-8", errors="replace")
                else:
                    text = raw.decode("utf-8", errors="replace")
                if text.strip():
                    chunks.append(f"--- {path} ---\n{text}")
            except OSError as exc:
                chunks.append(f"--- {path} (read error: {exc}) ---")
        result[key] = "\n".join(chunks)

    return result


def has_audio_output_device() -> bool:
    """Return True if Windows reports at least one audio output device."""
    try:
        return int(ctypes.windll.winmm.waveOutGetNumDevs()) > 0
    except Exception:
        return True


def clean_vynody_app_data() -> None:
    """Delete Vynody app data directories when --clean-app-data is enabled."""
    for env_var in ("APPDATA", "LOCALAPPDATA"):
        root = os.environ.get(env_var)
        if not root:
            continue
        target = Path(root) / "Vynody"
        if target.exists():
            log_step(f"Cleaning app data directory: {target}")
            shutil.rmtree(target, ignore_errors=True)


def seed_close_window_action_exit() -> None:
    """Ensure close_window_action is 'exit' so WM_CLOSE exits instead of prompting."""
    import json

    app_data = os.environ.get("APPDATA")
    if not app_data:
        return
    prefs_path = Path(app_data) / "Vynody" / "Vynody" / "shared_preferences.json"
    prefs_path.parent.mkdir(parents=True, exist_ok=True)
    data: dict[str, Any] = {}
    if prefs_path.is_file():
        try:
            loaded = json.loads(prefs_path.read_text(encoding="utf-8"))
            if isinstance(loaded, dict):
                data = loaded
        except Exception:
            data = {}
    if data.get("flutter.close_window_action") != "exit":
        data["flutter.close_window_action"] = "exit"
        prefs_path.write_text(json.dumps(data), encoding="utf-8")
        log_step(f"Seeded flutter.close_window_action='exit' in {prefs_path}")


def install_inno_setup(
    installer: Path,
    install_dir: Path,
    log_path: Optional[Path] = None,
) -> Path:
    """Silently install Vynody using the Inno Setup installer."""
    if not installer.is_file():
        raise E2EError(f"Installer not found: {installer}")
    if install_dir.exists():
        shutil.rmtree(install_dir, ignore_errors=True)

    cmd = [
        str(installer),
        "/VERYSILENT",
        "/SUPPRESSMSGBOXES",
        "/NORESTART",
        f"/DIR={install_dir}",
    ]
    if log_path is not None:
        log_path.parent.mkdir(parents=True, exist_ok=True)
        cmd.append(f"/LOG={log_path}")

    log_step(f"Installing {installer} to {install_dir}...")
    proc = subprocess.run(cmd, check=False)
    if proc.returncode != 0:
        if log_path is not None and log_path.is_file():
            try:
                log_tail = "\n".join(log_path.read_text(encoding="utf-8", errors="replace").splitlines()[-40:])
                if log_tail:
                    log_step(f"Inno Setup log tail ({log_path}):\n{log_tail}")
            except Exception:
                pass
        raise E2EError(f"Installer exited with code {proc.returncode}")

    exe = install_dir / "Vynody.exe"
    if not exe.is_file():
        raise E2EError(f"Installed executable not found at {exe}")
    return exe


def safe_foreground(window: Any) -> None:
    """Bring a pywinauto window wrapper/specification to foreground with retries."""
    for _ in range(3):
        try:
            wrapper = window.wrapper_object() if hasattr(window, "wrapper_object") else window
            wrapper.set_focus()
            return
        except Exception:
            try:
                hwnd = window.handle
                ctypes.windll.user32.SetForegroundWindow(hwnd)
                return
            except Exception:
                time.sleep(0.25)


def check_process_alive(proc: subprocess.Popen[bytes], tracked_pids: set[int]) -> set[int]:
    """Ensure the launched Vynody process (or a single-instance successor) is alive."""
    current_pids = list_vynody_pids()
    tracked_pids.update(current_pids)
    if proc.poll() is not None and not current_pids:
        raise E2EError(
            f"Vynody.exe exited prematurely with code {proc.returncode}"
        )
    if not current_pids:
        raise E2EError("No Vynody.exe process is running.")
    return current_pids


def check_no_crash_dialogs(desktop: Any) -> None:
    """Fail immediately if Windows Error Reporting or a crash dialog appeared."""
    for win in desktop.windows():
        try:
            title = (win.window_text() or "").strip()
            cls = (win.class_name() or "").strip()
        except Exception:
            continue
        lower_title = title.lower()
        if "werfault" in cls.lower() or "has stopped working" in lower_title or "vynody error" in lower_title:
            raise E2EError(f"Detected crash/error dialog: title={title!r}, class={cls!r}")


def get_process_windows(desktop: Any, pids: set[int]) -> list[Any]:
    """Return all top-level windows belonging to any PID in `pids`."""
    matches: list[Any] = []
    for win in desktop.windows():
        try:
            if win.process_id() in pids:
                matches.append(win)
        except Exception:
            continue
    return matches


def wait_for_main_window(
    desktop: Any,
    proc: subprocess.Popen[bytes],
    tracked_pids: set[int],
    timeout: float = WINDOW_WAIT_TIMEOUT,
) -> Any:
    """Wait for the main Vynody top-level window and enable Flutter UIA tree."""
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        pids = check_process_alive(proc, tracked_pids)
        check_no_crash_dialogs(desktop)
        for win in get_process_windows(desktop, pids):
            try:
                title = (win.window_text() or "").strip()
                if title == "Vynody" and win.is_visible():
                    # Probe descendants so Flutter enables Windows UIA semantics.
                    try:
                        _ = win.descendants()
                    except Exception:
                        pass
                    return win
            except Exception:
                continue
        time.sleep(0.5)
    raise E2EError(f"Timed out after {timeout}s waiting for main 'Vynody' window.")


def find_element(
    root: Any,
    *,
    auto_id: Optional[str] = None,
    names: tuple[str, ...] = (),
    name_substrings: tuple[str, ...] = (),
    control_type: Optional[str] = None,
    timeout: float = CONTROL_WAIT_TIMEOUT,
    poll_interval: float = 0.15,
) -> Optional[Any]:
    """Search UIA descendants by AutomationId first, then exact Name or substring."""
    deadline = time.monotonic() + timeout
    lower_names = {n.lower() for n in names}
    lower_subs = tuple(s.lower() for s in name_substrings)

    while True:
        try:
            descendants = root.descendants()
        except Exception:
            descendants = []

        exact_match: Optional[Any] = None
        sub_match: Optional[Any] = None

        for elem in descendants:
            try:
                info = elem.element_info
                if control_type and (info.control_type or "") != control_type:
                    continue

                if auto_id and (info.automation_id or "") == auto_id:
                    return elem

                if lower_names or lower_subs:
                    elem_name = (info.name or "").strip().lower()
                    if not elem_name:
                        continue
                    if exact_match is None and lower_names and elem_name in lower_names:
                        exact_match = elem
                    elif sub_match is None and lower_subs and any(sub in elem_name for sub in lower_subs):
                        sub_match = elem
            except Exception:
                continue

        if exact_match is not None:
            return exact_match
        if sub_match is not None:
            return sub_match

        if time.monotonic() >= deadline:
            return None
        time.sleep(poll_interval)


def activate_element(window: Any, elem: Any, description: str, *, prefer_click: bool = False) -> None:
    """Invoke a UIA control or fall back to clicking its bounding rectangle center."""
    safe_foreground(window)
    if not prefer_click:
        try:
            elem.invoke()
            log_step(f"Invoked {description} via UIA invoke().")
            return
        except Exception:
            pass

    try:
        rect = elem.rectangle()
        if rect.width() > 0 and rect.height() > 0:
            elem.click_input()
            log_step(f"Clicked {description} via click_input().")
            return
    except Exception as exc:
        raise E2EError(f"Failed to activate {description}: {exc}") from exc

    raise E2EError(f"Element {description} had empty bounds and could not be invoked.")


def dismiss_onboarding_if_present(main_win: Any, *, clean_app_data: bool = False) -> None:
    """Close the first-launch MusicFoldersDialog if it automatically opened."""
    log_step("Checking for first-launch onboarding dialog...")
    add_local = find_element(
        main_win,
        auto_id="vynody.music_folders.add_local_folder",
        names=("Local Folder", "本地文件夹"),
        timeout=3.5 if clean_app_data else 0.3,
    )
    if add_local is None:
        log_step("No onboarding dialog open.")
        return

    log_step("Onboarding dialog detected; closing it before running test sequence...")
    close_btn = find_element(
        main_win,
        auto_id="vynody.music_folders.close",
        names=("Cancel", "关闭", "Close"),
        timeout=3.0,
    )
    if close_btn is not None:
        activate_element(main_win, close_btn, "onboarding close button")
    else:
        from pywinauto.keyboard import send_keys

        safe_foreground(main_win)
        send_keys("{ESC}")

    deadline = time.monotonic() + 8.0
    while time.monotonic() < deadline:
        still_open = find_element(
            main_win,
            auto_id="vynody.music_folders.add_local_folder",
            names=("Local Folder", "本地文件夹"),
            timeout=0.5,
        )
        if still_open is None:
            log_step("Onboarding dialog closed.")
            return
        time.sleep(0.3)

    raise E2EError("Onboarding dialog did not close after clicking close.")


def _reveal_titlebar(main_win: Any) -> None:
    """Move mouse near the top-right titlebar so auto-hidden titlebar controls appear."""
    try:
        from pywinauto import mouse

        safe_foreground(main_win)
        rect = main_win.rectangle()
        if rect.width() > 300 and rect.height() > 100:
            mouse.move(coords=(rect.right - 220, rect.top + 20))
            time.sleep(0.25)
    except Exception:
        pass


def open_desktop_lyrics(desktop: Any, main_win: Any, proc: subprocess.Popen[bytes], tracked_pids: set[int]) -> None:
    """Step: Open Desktop Lyrics and verify window/state change."""
    log_step("Step 1: Opening Desktop Lyrics...")
    before_hwnds = {w.handle for w in get_process_windows(desktop, tracked_pids)}

    btn = find_element(
        main_win,
        auto_id="vynody.titlebar.desktop_lyrics",
        names=("Desktop Lyrics", "桌面歌词", "Close Desktop Lyrics", "关闭桌面歌词"),
        timeout=0.5,
    )
    if btn is None:
        _reveal_titlebar(main_win)
        btn = find_element(
            main_win,
            auto_id="vynody.titlebar.desktop_lyrics",
            names=("Desktop Lyrics", "桌面歌词", "Close Desktop Lyrics", "关闭桌面歌词"),
            timeout=CONTROL_WAIT_TIMEOUT,
        )
    if btn is None:
        raise E2EError("Could not find Desktop Lyrics titlebar button.")

    current_name = (btn.window_text() or btn.element_info.name or "").strip()
    if current_name in ("Close Desktop Lyrics", "关闭桌面歌词"):
        log_step(f"Desktop Lyrics is already open (button={current_name!r}).")
        return

    activate_element(main_win, btn, "Desktop Lyrics button")

    deadline = time.monotonic() + 10.0
    while time.monotonic() < deadline:
        check_process_alive(proc, tracked_pids)
        check_no_crash_dialogs(desktop)

        # Check either button label toggled to close, or an extra window appeared.
        toggled = find_element(
            main_win,
            names=("Close Desktop Lyrics", "关闭桌面歌词"),
            timeout=0.5,
        )
        after_hwnds = {w.handle for w in get_process_windows(desktop, tracked_pids)}
        if toggled is not None or len(after_hwnds - before_hwnds) > 0:
            log_step(
                f"Desktop Lyrics opened (new_windows={len(after_hwnds - before_hwnds)}, "
                f"toggled_label={toggled is not None})."
            )
            return
        time.sleep(0.4)

    raise E2EError("Desktop Lyrics did not open or toggle state within timeout.")


def _find_standalone_queue_window(
    desktop: Any,
    pids: set[int],
    *,
    before_hwnds: Optional[set[int]] = None,
) -> Optional[Any]:
    for win in get_process_windows(desktop, pids):
        try:
            title = (win.window_text() or "").strip()
            if (
                title in ("Play Queue - Vynody", "播放队列 - Vynody")
                or ("queue" in title.lower() and "vynody" in title.lower())
                or ("队列" in title and "Vynody" in title)
            ):
                return win
            if (
                before_hwnds is not None
                and win.handle not in before_hwnds
                and (win.class_name() or "") == "FLUTTER_MULTI_WINDOW_WIN32_WINDOW"
                and win.is_visible()
            ):
                return win
        except Exception:
            continue
    return None


def open_standalone_queue(desktop: Any, main_win: Any, proc: subprocess.Popen[bytes], tracked_pids: set[int]) -> None:
    """Step: Expand queue drawer and detach to Standalone Queue Window."""
    log_step("Step 2: Opening Play Queue drawer and detaching Standalone Queue Window...")
    pids = check_process_alive(proc, tracked_pids)
    existing = _find_standalone_queue_window(desktop, pids)
    if existing is not None:
        log_step(f"Standalone Queue Window is already open: title={existing.window_text()!r}")
        return

    before_hwnds = {w.handle for w in get_process_windows(desktop, pids)}

    detach_btn = find_element(
        main_win,
        auto_id="vynody.queue.detach_standalone",
        names=("Detach to Standalone Window", "分离为独立窗口"),
        timeout=0.0,
    )
    if detach_btn is None:
        queue_btn = find_element(
            main_win,
            auto_id="vynody.titlebar.play_queue",
            names=("Expand Play Queue", "展开播放队列", "Collapse Play Queue", "收起播放队列"),
            timeout=0.5,
        )
        if queue_btn is None:
            _reveal_titlebar(main_win)
            queue_btn = find_element(
                main_win,
                auto_id="vynody.titlebar.play_queue",
                names=("Expand Play Queue", "展开播放队列", "Collapse Play Queue", "收起播放队列"),
                timeout=CONTROL_WAIT_TIMEOUT,
            )
        if queue_btn is None:
            raise E2EError("Could not find Play Queue button in titlebar.")

        activate_element(main_win, queue_btn, "Play Queue button")

        detach_btn = find_element(
            main_win,
            auto_id="vynody.queue.detach_standalone",
            names=("Detach to Standalone Window", "分离为独立窗口"),
            timeout=CONTROL_WAIT_TIMEOUT,
        )
        if detach_btn is None:
            raise E2EError("Could not find 'Detach to Standalone Window' button in right queue drawer.")

    activate_element(main_win, detach_btn, "Detach to Standalone Window button", prefer_click=True)

    deadline = time.monotonic() + WINDOW_WAIT_TIMEOUT
    while time.monotonic() < deadline:
        pids = check_process_alive(proc, tracked_pids)
        check_no_crash_dialogs(desktop)
        win = _find_standalone_queue_window(desktop, pids, before_hwnds=before_hwnds)
        if win is not None:
            log_step(
                f"Standalone Queue Window detected: hwnd={win.handle} "
                f"class={win.class_name()!r} title={win.window_text()!r}"
            )
            return
        time.sleep(0.2)

    raise E2EError("Timed out waiting for Standalone Queue Window.")


def wait_for_file_dialog(
    desktop: Any,
    main_win: Any,
    proc: subprocess.Popen[bytes],
    tracked_pids: set[int],
) -> Any:
    """Wait for the native Windows #32770 folder picker dialog owned by Vynody."""
    deadline = time.monotonic() + DIALOG_WAIT_TIMEOUT
    while time.monotonic() < deadline:
        pids = check_process_alive(proc, tracked_pids)
        check_no_crash_dialogs(desktop)
        candidates = list(desktop.windows())
        try:
            candidates.extend(main_win.children(class_name="#32770"))
        except Exception:
            pass
        for win in candidates:
            try:
                if win.process_id() in pids and (win.class_name() or "") == "#32770" and win.is_visible():
                    return win
            except Exception:
                continue
        time.sleep(0.2)
    raise E2EError("Timed out waiting for native Windows folder picker (#32770).")


def navigate_file_dialog_to(dialog: Any, target_dir: Path, stay_seconds: float) -> None:
    """Navigate the Windows IFileDialog address bar (Alt+D) to `target_dir` and dwell."""
    from pywinauto.keyboard import send_keys

    safe_foreground(dialog)
    time.sleep(0.25)
    # Alt+D focuses the Explorer/IFileDialog address bar across all Windows locales.
    send_keys("%d")
    time.sleep(0.25)
    # Use with_spaces / raw text via clipboard-free send_keys; escape special pywinauto braces.
    escaped = (
        str(target_dir)
        .replace("{", "{{}")
        .replace("}", "{}}")
        .replace("+", "{+}")
        .replace("^", "{^}")
        .replace("%", "{%}")
        .replace("~", "{~}")
    )
    send_keys(escaped, with_spaces=True, pause=0.01)
    send_keys("{ENTER}")
    log_step(f"Navigated file dialog to {target_dir}; staying {stay_seconds:.1f}s...")
    time.sleep(stay_seconds)


def confirm_file_dialog(dialog: Any, target_dir: Path) -> None:
    """Confirm the selected directory in Windows IFileDialog."""
    # Try standard Win32 Select Folder button (Control ID 1) first.
    confirm_btn = find_element(
        dialog,
        auto_id="1",
        names=("Select Folder", "选择文件夹"),
        control_type="Button",
        timeout=3.0,
    )
    if confirm_btn is None:
        raise E2EError("Could not find 'Select Folder' confirm button (auto_id='1') in #32770.")

    activate_element(dialog, confirm_btn, "Select Folder confirm button")
    time.sleep(0.6)

    try:
        if not dialog.exists(timeout=0.5):
            log_step("Native folder picker closed after confirm.")
            return
    except Exception:
        log_step("Native folder picker closed after confirm.")
        return

    # Fallback: explicitly populate Folder edit control (Control ID 1152) and click ID 1 again.
    log_step("File dialog still open; setting Folder edit box (auto_id='1152') explicitly...")
    folder_edit = find_element(dialog, auto_id="1152", control_type="Edit", timeout=2.0)
    if folder_edit is not None:
        safe_foreground(dialog)
        folder_edit.set_edit_text(str(target_dir))
        time.sleep(0.2)
    activate_element(dialog, confirm_btn, "Select Folder confirm button (retry)")

    deadline = time.monotonic() + 6.0
    while time.monotonic() < deadline:
        try:
            if not dialog.exists(timeout=0.3):
                log_step("Native folder picker closed after retry.")
                return
        except Exception:
            log_step("Native folder picker closed after retry.")
            return
        time.sleep(0.25)

    raise E2EError("Native folder picker (#32770) remained open after confirming selection.")


_TIME_PAIR_RE = re.compile(r"^(\d{1,2}):(\d{2})(?:\n|\s*/\s*)\d{1,2}:\d{2}")
_TIME_SINGLE_RE = re.compile(r"^(\d{1,2}):(\d{2})$")


def _read_playback_position_seconds(main_win: Any) -> Optional[int]:
    """Read the current playback position (seconds) from UIA time labels."""
    try:
        descendants = main_win.descendants()
    except Exception:
        return None

    pair_candidates: list[int] = []
    single_candidates: list[int] = []
    for elem in descendants:
        try:
            name = (elem.element_info.name or "").strip()
            if not name:
                continue
            m = _TIME_PAIR_RE.match(name)
            if m:
                pair_candidates.append(int(m.group(1)) * 60 + int(m.group(2)))
                continue
            m2 = _TIME_SINGLE_RE.match(name)
            if m2:
                single_candidates.append(int(m2.group(1)) * 60 + int(m2.group(2)))
        except Exception:
            continue

    if pair_candidates:
        return pair_candidates[0]
    if single_candidates:
        return min(single_candidates)
    return None


def open_picker_select_folder_and_play(
    desktop: Any,
    main_win: Any,
    proc: subprocess.Popen[bytes],
    tracked_pids: set[int],
    fixtures: dict[str, Path],
    stay_seconds: float,
    play_seconds: float,
    *,
    skip_playback_check: bool = False,
) -> None:
    """Step: Open root folder picker, browse directories, select music folder, scan & play."""
    log_step("Step 3: Opening Root Directory dialog and native folder picker...")
    safe_foreground(main_win)

    add_source_btn = find_element(
        main_win,
        auto_id="vynody.folder.add_media_source",
        names=("Add Media Source", "添加媒体源"),
        timeout=CONTROL_WAIT_TIMEOUT,
    )
    if add_source_btn is None:
        raise E2EError("Could not find 'Add Media Source' button on FolderRootView.")

    activate_element(main_win, add_source_btn, "Add Media Source button")

    add_local_btn = find_element(
        main_win,
        auto_id="vynody.music_folders.add_local_folder",
        names=("Local Folder", "本地文件夹"),
        timeout=CONTROL_WAIT_TIMEOUT,
    )
    if add_local_btn is None:
        raise E2EError("Could not find 'Local Folder' button inside MusicFoldersDialog.")

    activate_element(main_win, add_local_btn, "Local Folder button")

    file_dialog = wait_for_file_dialog(desktop, main_win, proc, tracked_pids)
    log_step(f"Native folder picker opened; staying {stay_seconds:.1f}s on initial directory...")
    time.sleep(stay_seconds)

    for key in ("nav_alpha", "nav_beta", "nav_beta_sub", "nav_gamma"):
        check_process_alive(proc, tracked_pids)
        check_no_crash_dialogs(desktop)
        navigate_file_dialog_to(file_dialog, fixtures[key], stay_seconds)

    check_process_alive(proc, tracked_pids)
    check_no_crash_dialogs(desktop)
    navigate_file_dialog_to(file_dialog, fixtures["music_dir"], stay_seconds)
    confirm_file_dialog(file_dialog, fixtures["music_dir"])

    log_step("Waiting for selected folder to appear in MusicFoldersDialog and clicking Save & Scan...")
    music_folder_name = fixtures["music_dir"].name
    selected_entry = find_element(
        main_win,
        name_substrings=(music_folder_name,),
        timeout=1.5,
    )
    if selected_entry is None:
        # The folder list in MusicFoldersDialog may be scrolled to the top when many
        # folders exist; scroll down over the dialog to bring the newly added item into view.
        try:
            from pywinauto import mouse

            safe_foreground(main_win)
            rect = main_win.rectangle()
            center = (rect.left + rect.width() // 2, rect.top + rect.height() // 2)
            for _ in range(6):
                mouse.scroll(coords=center, wheel_dist=-8)
                time.sleep(0.15)
                selected_entry = find_element(
                    main_win,
                    name_substrings=(music_folder_name,),
                    timeout=0.3,
                )
                if selected_entry is not None:
                    break
        except Exception:
            pass
    if selected_entry is None:
        raise E2EError(f"Selected folder '{music_folder_name}' did not appear in MusicFoldersDialog.")

    save_scan_btn = find_element(
        main_win,
        auto_id="vynody.music_folders.save_and_scan",
        names=("Save & Scan", "保存并扫描"),
        timeout=CONTROL_WAIT_TIMEOUT,
    )
    if save_scan_btn is None:
        raise E2EError("Could not find 'Save & Scan' button in MusicFoldersDialog.")

    activate_element(main_win, save_scan_btn, "Save & Scan button")

    # Wait for MusicFoldersDialog to close
    deadline = time.monotonic() + 10.0
    while time.monotonic() < deadline:
        if (
            find_element(
                main_win,
                auto_id="vynody.music_folders.save_and_scan",
                names=("Save & Scan", "保存并扫描"),
                timeout=0.0,
            )
            is None
        ):
            break
        time.sleep(0.15)

    log_step(f"Step 4: Opening scanned folder '{music_folder_name}' and playing test track...")
    root_folder_item = find_element(
        main_win,
        name_substrings=(music_folder_name,),
        control_type="Button",
        timeout=SCAN_WAIT_TIMEOUT,
    )
    if root_folder_item is None:
        raise E2EError(f"Folder '{music_folder_name}' did not appear in FolderRootView after scan.")

    activate_element(main_win, root_folder_item, f"folder '{music_folder_name}'")

    track_item = find_element(
        main_win,
        name_substrings=("e2e_track_01",),
        timeout=SCAN_WAIT_TIMEOUT,
    )
    if track_item is None:
        raise E2EError("Test track 'e2e_track_01' did not appear after opening folder.")

    activate_element(main_win, track_item, "test track 'e2e_track_01'")

    if skip_playback_check:
        wait_sec = min(play_seconds, 2.0)
        log_step(
            f"Skipping playback progress bar check (no audio output device / --skip-playback-check); "
            f"monitoring process health for {wait_sec:.1f}s..."
        )
        end_time = time.monotonic() + wait_sec
        while time.monotonic() < end_time:
            check_process_alive(proc, tracked_pids)
            check_no_crash_dialogs(desktop)
            time.sleep(0.3)
        return

    log_step(f"Verifying playback starts and progress bar advances for {play_seconds:.1f}s...")
    end_time = time.monotonic() + play_seconds
    observed_positions: list[int] = []
    while time.monotonic() < end_time:
        check_process_alive(proc, tracked_pids)
        check_no_crash_dialogs(desktop)
        pos = _read_playback_position_seconds(main_win)
        if pos is not None and (not observed_positions or pos != observed_positions[-1]):
            observed_positions.append(pos)
        time.sleep(0.3)

    if len(observed_positions) < 2 or max(observed_positions) <= min(observed_positions):
        raise E2EError(
            f"Playback progress bar did not advance during {play_seconds:.1f}s "
            f"(observed positions: {observed_positions})."
        )
    log_step(
        "Playback progress verified advancing: "
        + " -> ".join(f"{p // 60}:{p % 60:02d}" for p in observed_positions)
    )


def collect_failure_artifacts(
    artifacts_dir: Path,
    desktop: Any,
    main_win: Optional[Any],
    log_offsets: dict[Path, int],
) -> None:
    """Save screenshot, UIA window/control dumps, and logs into artifacts_dir."""
    artifacts_dir.mkdir(parents=True, exist_ok=True)
    log_step(f"Collecting failure diagnostics in {artifacts_dir}...")

    # 1. Full-screen screenshot
    try:
        from PIL import ImageGrab  # type: ignore

        img = ImageGrab.grab(all_screens=True)
        img.save(artifacts_dir / "failure_screenshot.png")
    except Exception as exc:
        (artifacts_dir / "screenshot_error.txt").write_text(str(exc), encoding="utf-8")

    # 2. Top-level windows dump
    if desktop is not None:
        lines: list[str] = []
        for win in desktop.windows():
            try:
                lines.append(
                    f"pid={win.process_id()} hwnd={win.handle} visible={win.is_visible()} "
                    f"class={win.class_name()!r} title={win.window_text()!r}"
                )
            except Exception:
                continue
        (artifacts_dir / "top_level_windows.txt").write_text("\n".join(lines), encoding="utf-8")

    # 3. Main window UIA descendants dump
    if main_win is not None:
        try:
            desc_lines: list[str] = []
            for elem in main_win.descendants():
                try:
                    info = elem.element_info
                    desc_lines.append(
                        f"type={info.control_type!r} aid={info.automation_id!r} "
                        f"name={info.name!r} rect={elem.rectangle()}"
                    )
                except Exception:
                    continue
            (artifacts_dir / "main_window_uia.txt").write_text(
                "\n".join(desc_lines), encoding="utf-8"
            )
        except Exception as exc:
            (artifacts_dir / "main_window_uia_error.txt").write_text(str(exc), encoding="utf-8")

    # 4. Logs
    found = find_log_files()
    for key, paths in found.items():
        for idx, p in enumerate(paths):
            try:
                shutil.copy2(p, artifacts_dir / f"{key}_{idx}_{p.name}")
            except Exception:
                pass

    appended = read_appended_logs(log_offsets)
    for key, content in appended.items():
        if content:
            (artifacts_dir / f"appended_{key}.log").write_text(content, encoding="utf-8")


def verify_logs(
    log_offsets: dict[Path, int],
    music_dir: Path,
    *,
    skip_playback_check: bool = False,
) -> None:
    """Assert logs contain no fatal errors and confirm root folder add was recorded."""
    appended = read_appended_logs(log_offsets)
    vynody_log = appended.get("vynody", "")
    runner_log = appended.get("runner", "")

    for source_name, content in (("vynody.log", vynody_log), ("runner-launch.log", runner_log)):
        for marker in FATAL_LOG_MARKERS:
            if marker in content:
                raise E2EError(f"Detected fatal log marker {marker!r} in {source_name}.")

    if vynody_log:
        normalized_name = music_dir.name
        if "[ScannerService] addRootPath:" not in vynody_log or normalized_name not in vynody_log:
            raise E2EError(
                f"Expected '[ScannerService] addRootPath:' with '{normalized_name}' in vynody.log."
            )
        if skip_playback_check:
            if "e2e_track_01.wav" not in vynody_log:
                raise E2EError(
                    "Expected e2e_track_01.wav playback attempt log in vynody.log."
                )
            log_step(
                "Verified ScannerService root folder addition and track playback attempt in vynody.log "
                "(playback completion check skipped)."
            )
        else:
            if (
                "[PlayerController] play() completed: set isPlaying=true" not in vynody_log
                or "e2e_track_01.wav" not in vynody_log
            ):
                raise E2EError(
                    "Expected e2e_track_01.wav playback completion log in vynody.log."
                )
            log_step("Verified ScannerService root folder addition and track playback in vynody.log.")
    else:
        raise E2EError("vynody.log appended output was empty; cannot verify playback.")


def graceful_shutdown(main_win: Optional[Any], tracked_pids: set[int]) -> None:
    """Close main window gracefully and confirm all Vynody.exe processes exit."""
    if main_win is not None:
        log_step("Closing main Vynody window gracefully...")
        try:
            main_win.close()
        except Exception:
            try:
                from pywinauto.keyboard import send_keys

                safe_foreground(main_win)
                send_keys("%{F4}")
            except Exception:
                pass

        deadline = time.monotonic() + 10.0
        while time.monotonic() < deadline:
            remaining = list_vynody_pids() & tracked_pids
            if not remaining:
                log_step("All Vynody.exe processes exited cleanly.")
                return
            time.sleep(0.4)

    remaining = list_vynody_pids() & tracked_pids
    if remaining:
        log_step(f"Force-terminating leftover Vynody.exe PIDs: {sorted(remaining)}")
        kill_vynody_processes(remaining)


def parse_args(argv: Optional[list[str]] = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Run Vynody Windows E2E UI integration test.")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--installer", type=Path, help="Path to Inno Setup .exe installer.")
    group.add_argument(
        "--exe",
        type=Path,
        help=f"Path to existing Vynody.exe (default: {DEFAULT_EXE_PATH} if present).",
    )
    parser.add_argument(
        "--install-dir",
        type=Path,
        default=Path(DEFAULT_INSTALL_DIR),
        help=f"Target install directory when --installer is used (default: {DEFAULT_INSTALL_DIR}).",
    )
    parser.add_argument(
        "--clean-app-data",
        action="store_true",
        help="Clear %%APPDATA%%\\Vynody and %%LOCALAPPDATA%%\\Vynody before launching (CI mode).",
    )
    parser.add_argument(
        "--kill-existing",
        action="store_true",
        help="Terminate any already-running Vynody.exe before starting the test.",
    )
    parser.add_argument(
        "--artifacts-dir",
        type=Path,
        default=DEFAULT_ARTIFACTS_DIR,
        help=f"Directory to store failure screenshots/logs (default: {DEFAULT_ARTIFACTS_DIR}).",
    )
    parser.add_argument(
        "--stay-seconds",
        type=float,
        default=2.5,
        help="Seconds to stay in each directory in the native file picker (default: 2.5).",
    )
    parser.add_argument(
        "--play-seconds",
        type=float,
        default=5.0,
        help="Seconds to keep playing after starting the test track (default: 5.0).",
    )
    parser.add_argument(
        "--step-delay",
        type=float,
        default=0.0,
        help="Seconds to wait between major E2E steps (default: 0.0).",
    )
    parser.add_argument(
        "--skip-playback-check",
        action="store_true",
        help="Skip playback progress bar and completion log assertions (auto-enabled when no audio output device is present).",
    )
    parser.add_argument(
        "--keep-fixtures",
        action="store_true",
        help="Keep generated temporary test audio fixtures after completion.",
    )
    return parser.parse_args(argv)


def main(argv: Optional[list[str]] = None) -> int:
    if sys.platform != "win32":
        print("This E2E test only supports Windows.", file=sys.stderr)
        return 2

    args = parse_args(argv)

    try:
        from pywinauto import Desktop
    except ImportError as exc:
        print(
            f"Missing dependency ({exc}). Install with: python -m pip install pywinauto pillow",
            file=sys.stderr,
        )
        return 2

    pre_existing_pids = list_vynody_pids()
    if pre_existing_pids:
        if args.installer or args.clean_app_data or args.kill_existing:
            log_step(f"Terminating pre-existing Vynody.exe processes: {sorted(pre_existing_pids)}")
            kill_vynody_processes(pre_existing_pids)
            time.sleep(1.0)
        else:
            print(
                f"Vynody.exe is already running (PIDs: {sorted(pre_existing_pids)}). "
                "Close it first or pass --kill-existing.",
                file=sys.stderr,
            )
            return 1

    if args.clean_app_data:
        clean_vynody_app_data()
        seed_close_window_action_exit()

    audio_available = has_audio_output_device()
    skip_playback_check = args.skip_playback_check or not audio_available
    if not audio_available:
        log_step("No Windows audio output device detected; playback progress check will be skipped.")
    elif args.skip_playback_check:
        log_step("--skip-playback-check enabled; playback progress check will be skipped.")

    fixture_root = Path(tempfile.mkdtemp(prefix=f"vynody_e2e_{os.getpid()}_"))
    installed_by_test = False
    proc: Optional[subprocess.Popen[bytes]] = None
    tracked_pids: set[int] = set()
    main_win: Optional[Any] = None
    desktop: Optional[Any] = None
    log_offsets = record_log_offsets()

    try:
        fixtures = create_test_fixtures(fixture_root)
        log_step(f"Created temporary E2E fixtures at {fixture_root}")

        if args.installer is not None:
            install_log = args.artifacts_dir / "inno_setup_install.log"
            exe_path = install_inno_setup(args.installer, args.install_dir, log_path=install_log)
            installed_by_test = True
        else:
            exe_path = args.exe if args.exe is not None else DEFAULT_EXE_PATH
            if not exe_path.is_file():
                raise E2EError(
                    f"Vynody.exe not found at {exe_path}. Build first or pass --exe / --installer."
                )

        log_step(f"Launching {exe_path}...")
        proc = subprocess.Popen([str(exe_path)], cwd=str(exe_path.parent))
        tracked_pids.add(proc.pid)

        desktop = Desktop(backend="uia")
        main_win = wait_for_main_window(desktop, proc, tracked_pids)
        log_step("Main window is ready.")

        dismiss_onboarding_if_present(main_win, clean_app_data=args.clean_app_data)
        if args.step_delay > 0:
            time.sleep(args.step_delay)
        open_desktop_lyrics(desktop, main_win, proc, tracked_pids)
        if args.step_delay > 0:
            time.sleep(args.step_delay)
        open_standalone_queue(desktop, main_win, proc, tracked_pids)
        if args.step_delay > 0:
            time.sleep(args.step_delay)
        open_picker_select_folder_and_play(
            desktop,
            main_win,
            proc,
            tracked_pids,
            fixtures,
            stay_seconds=args.stay_seconds,
            play_seconds=args.play_seconds,
            skip_playback_check=skip_playback_check,
        )
        if args.step_delay > 0:
            time.sleep(args.step_delay)

        verify_logs(log_offsets, fixtures["music_dir"], skip_playback_check=skip_playback_check)
        graceful_shutdown(main_win, tracked_pids)
        log_step("Windows E2E integration test PASSED!")
        return 0
    except Exception as exc:
        print(f"[E2E ERROR] {exc}", file=sys.stderr, flush=True)
        collect_failure_artifacts(args.artifacts_dir, desktop, main_win, log_offsets)
        if tracked_pids:
            kill_vynody_processes(tracked_pids)
        return 1
    finally:
        if installed_by_test and args.install_dir.exists():
            shutil.rmtree(args.install_dir, ignore_errors=True)
        if not args.keep_fixtures and fixture_root.exists():
            shutil.rmtree(fixture_root, ignore_errors=True)


if __name__ == "__main__":
    raise SystemExit(main())
