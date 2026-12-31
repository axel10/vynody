"""Windows helper integration tests. All executables and data are disposable fixtures."""

import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import unittest
import uuid
import zipfile

if os.name == "nt":
    import winreg

SOURCE = Path(__file__).resolve().parents[1] / "windows" / "updater"
DART = os.environ.get("DART") or shutil.which("dart")
FIXTURE = r"""
using System;
using System.IO;

class Fixture {
    static int Main(string[] args) {
        if (args.Length == 0) File.WriteAllText("restarted", "yes");
        else if (args[0] == "play") {
            Console.WriteLine("playing");
            if (Console.ReadLine() == "fail") return 1;
        }
        else File.WriteAllLines("setup-args", args);
        return 0;
    }
}
"""


@unittest.skipUnless(os.name == "nt", "Windows only")
class WindowsUpdaterTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        folder = tempfile.TemporaryDirectory()
        cls.addClassCleanup(folder.cleanup)
        build = Path(folder.name)
        compiler = Path(os.environ["WINDIR"]) / "Microsoft.NET/Framework64/v4.0.30319/csc.exe"
        cls.helper = build / "VynodyUpdater.exe"
        cls.fixture = build / "Fixture.exe"

        # Do not read/write any real installation key or acquire a running
        # Vynody instance's mutex during these tests.
        unique = "VynodyUpdateTest" + uuid.uuid4().hex
        cls.key = "Software\\" + unique
        source = (SOURCE / "Updater.cs").read_text(encoding="utf-8")
        source = source.replace("Vynody_SingleInstance_Mutex", unique).replace(
            r"Software\Microsoft\Windows\CurrentVersion\Uninstall\app.vynody.player_is1", cls.key
        )
        (build / "Updater.cs").write_text(source, encoding="utf-8-sig")
        (build / "Fixture.cs").write_text(FIXTURE, encoding="utf-8")
        common = [compiler, "/nologo", "/platform:x64", "/target:winexe"]
        subprocess.run([*common, "/reference:System.IO.Compression.dll",
                        "/reference:System.IO.Compression.FileSystem.dll",
                        "/out:" + str(cls.helper), build / "Updater.cs",
                        SOURCE / "PortableUpdate.cs"], check=True)
        subprocess.run([*common, "/out:" + str(cls.fixture), build / "Fixture.cs"], check=True)

    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name) / "Vynody 音乐"
        self.job = Path(folder.name) / "download"
        self.job.mkdir()
        (self.root / "data").mkdir(parents=True)
        shutil.copy(self.fixture, self.root / "Vynody.exe")
        shutil.copy(self.helper, self.root / self.helper.name)
        shutil.copy(self.helper, self.job / self.helper.name)
        (self.root / "data/app.so").write_bytes(b"old")
        (self.root / "data/vynody-files.txt").write_text("obsolete.dll\n")
        (self.root / "obsolete.dll").write_bytes(b"obsolete")
        (self.root / "extra.dll").write_bytes(b"extra")
        (self.root / "playlists.json").write_bytes(b"preserve")

    def detect(self):
        return subprocess.check_output([self.root / self.helper.name, "--detect"], text=True).strip()

    def make_zip(self, extra=None):
        with zipfile.ZipFile(self.job / "update.zip", "w", zipfile.ZIP_DEFLATED) as archive:
            archive.write(self.fixture, "Vynody.exe")
            archive.write(self.helper, self.helper.name)
            archive.writestr("data/app.so", b"new")
            archive.writestr("data/icudtl.dat", b"icu")
            archive.writestr("flutter_windows.dll", b"flutter")
            archive.writestr("data/vynody-files.txt", b"data/app.so\n")
            if extra:
                archive.writestr(extra, b"no")

    def apply(self, kind="portable", restart=False, digest=None, confirm=True, crash=False):
        package = self.job / ("update.zip" if kind == "portable" else "setup.exe")
        checksum = digest or hashlib.sha256(package.read_bytes()).hexdigest()
        with subprocess.Popen([self.root / "Vynody.exe", "play"], cwd=self.root,
                              stdin=subprocess.PIPE, stdout=subprocess.PIPE) as player:
            try:
                self.assertEqual(player.stdout.readline().strip(), b"playing")
                with subprocess.Popen([self.job / self.helper.name, "--apply", str(player.pid),
                                       kind, checksum, "restart" if restart else "exit"],
                                      cwd=self.job, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                      stderr=subprocess.PIPE) as child:
                    line = child.stdout.readline().strip()
                    if digest is None:
                        self.assertEqual(line, b"READY")
                        if confirm:
                            (self.job / "pending").touch(exist_ok=False)
                        self.assertIsNone(child.poll())
                        self.assertEqual((self.root / "data/app.so").read_bytes(), b"old")
                    else:
                        self.assertFalse(line)
                    player.communicate(input=b"fail\n" if crash else b"quit\n", timeout=5)
                    _, error = child.communicate(timeout=10)
                    if not child.returncode and confirm and not crash:
                        self.assertFalse(package.exists())
                        self.assertFalse((self.job / "pending").exists())
                    return child.returncode, error
            finally:
                if player.poll() is None:
                    player.kill()

    def test_portable_on_exit_and_obsolete_file_cleanup(self):
        self.assertEqual(self.detect(), "portable")
        self.make_zip()
        self.assertEqual(self.apply(), (0, b""))
        self.assertEqual((self.root / "data/app.so").read_bytes(), b"new")
        self.assertFalse((self.root / "obsolete.dll").exists())
        self.assertEqual((self.root / "extra.dll").read_bytes(), b"extra")
        self.assertEqual((self.root / "playlists.json").read_bytes(), b"preserve")
        self.assertFalse((self.root / "restarted").exists())
        self.assertFalse(list(self.root.glob(".vynody-update-*")))

    def test_restart(self):
        self.make_zip()
        self.assertEqual(self.apply(restart=True), (0, b""))
        for _ in range(60):
            if (self.root / "restarted").exists():
                break
            time.sleep(0.05)
        self.assertTrue((self.root / "restarted").exists())

    @unittest.skipUnless(DART, "Requires Dart SDK")
    def test_detached_dart_process_handoff(self):
        # Pipe behavior differs between subprocess.Popen and a detached Dart
        # child on Windows. Exercise the production code with a real parent.
        handoff = SOURCE.parents[1] / "lib/player/update/windows_update_handoff.dart"
        script = self.job / "player.dart"
        script.write_text("""
import 'dart:io';
import 'HANDOFF';

Future<void> main(List<String> args) async {
  await startWindowsUpdater(
    helper: File(args[0]), job: Directory(args[1]),
    kind: 'portable', digest: args[2], restart: true,
  );
  exit(0);
}
""".replace("HANDOFF", handoff.as_uri()), encoding="utf-8")
        self.make_zip()
        package = self.job / "update.zip"
        checksum = hashlib.sha256(package.read_bytes()).hexdigest()
        player = self.root / "Vynody.exe"
        player.unlink()
        (self.job / self.helper.name).unlink()
        subprocess.run([DART, "compile", "exe", script, "-o", player], check=True, timeout=90)
        subprocess.run([player, self.root / self.helper.name, self.job, checksum],
                       cwd=self.root, check=True, timeout=30)
        for _ in range(100):
            if (self.root / "restarted").exists():
                break
            time.sleep(0.1)
        self.assertTrue((self.root / "restarted").exists())
        self.assertFalse(package.exists())
        self.assertFalse((self.job / "pending").exists())
        self.assertEqual((self.root / "data/app.so").read_bytes(), b"new")

    def test_bad_digest_never_acknowledged(self):
        self.make_zip()
        self.assertNotEqual(self.apply(digest="0" * 64)[0], 0)
        self.assertEqual((self.root / "data/app.so").read_bytes(), b"old")

    def test_missing_confirmation_skips_install(self):
        self.make_zip()
        self.assertEqual(self.apply(confirm=False), (0, b""))
        self.assertTrue((self.job / "update.zip").exists())
        self.assertEqual((self.root / "data/app.so").read_bytes(), b"old")

    def test_failed_player_exit_does_not_update_or_restart(self):
        self.make_zip()
        self.assertEqual(self.apply(restart=True, crash=True), (0, b""))
        self.assertTrue((self.job / "pending").exists())
        self.assertFalse((self.root / "restarted").exists())
        self.assertEqual((self.root / "data/app.so").read_bytes(), b"old")

    def test_unregistered_installer_does_not_fall_back_to_portable(self):
        (self.root / "unins000.exe").touch()
        result = subprocess.run([self.root / self.helper.name, "--detect"], capture_output=True)
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(result.stdout)

    def test_corrupted_previous_inventory_cannot_retire_an_unrelated_file(self):
        self.make_zip()
        (self.root / "data/vynody-files.txt").write_text("playlists.json\n")
        self.assertNotEqual(self.apply()[0], 0)
        self.assertEqual((self.root / "playlists.json").read_bytes(), b"preserve")
        self.assertEqual((self.root / "data/app.so").read_bytes(), b"old")

    def test_zip_slip_rejected(self):
        self.make_zip("data/../../escaped")
        self.assertNotEqual(self.apply()[0], 0)
        self.assertFalse(list(self.root.parent.rglob("escaped")))
        self.assertEqual((self.root / "data/app.so").read_bytes(), b"old")

    def test_conflict_rolls_back_files_already_replaced(self):
        self.make_zip()
        (self.root / "flutter_windows.dll").mkdir()
        self.assertNotEqual(self.apply()[0], 0)
        self.assertTrue((self.job / "pending").exists())
        self.assertEqual((self.root / "data/app.so").read_bytes(), b"old")
        self.assertFalse((self.root / "data/icudtl.dat").exists())
        self.assertTrue((self.root / "Vynody.exe").exists())
        self.assertTrue((self.root / "obsolete.dll").exists())

    def register_install(self):
        with winreg.CreateKey(winreg.HKEY_CURRENT_USER, self.key) as key:
            self.addCleanup(winreg.DeleteKey, winreg.HKEY_CURRENT_USER, self.key)
            winreg.SetValueEx(key, "InstallLocation", 0, winreg.REG_SZ, str(self.root) + "\\")
        self.assertEqual(self.detect(), "setup")

    def test_installer_uses_current_installation_and_scope(self):
        self.register_install()
        shutil.copy(self.fixture, self.job / "setup.exe")
        self.assertEqual(self.apply(kind="setup"), (0, b""))
        arguments = (self.job / "setup-args").read_text(encoding="utf-8").splitlines()
        self.assertIn("/CURRENTUSER", arguments)
        self.assertIn("/DIR=" + str(self.root), arguments)
        self.assertIn("/NORESTART", arguments)
        self.assertFalse((self.root / "restarted").exists())

    @unittest.skipUnless(os.environ.get("ISCC"), "Set ISCC to the Inno Setup compiler")
    def test_real_inno_setup_package(self):
        self.register_install()
        (self.job / "app.so").write_bytes(b"updated")
        (self.job / "vynody-files.txt").write_text("data/app.so\nflutter_windows.dll\n")
        script = self.job / "test.iss"
        script.write_text(r"""
[Setup]
AppName=Vynody Update Test
AppVersion=1.0.0
DefaultDirName={src}\unused
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesInstallIn64BitMode=x64compatible
Uninstallable=no
OutputDir=.
OutputBaseFilename=setup
[Files]
Source: "app.so"; DestDir: "{app}\data"; Flags: ignoreversion
Source: "vynody-files.txt"; DestDir: "{app}\data"; Flags: ignoreversion
""", encoding="utf-8-sig")
        subprocess.run([os.environ["ISCC"], "/Q", script], check=True)
        self.assertEqual(self.apply(kind="setup"), (0, b""))
        self.assertEqual((self.root / "data/app.so").read_bytes(), b"updated")
        self.assertFalse((self.root / "obsolete.dll").exists())
        self.assertTrue((self.root / "extra.dll").exists())
        self.assertEqual((self.root / "playlists.json").read_bytes(), b"preserve")


if __name__ == "__main__":
    unittest.main()
