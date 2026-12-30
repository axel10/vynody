// Built with the Windows .NET Framework compiler. Keep this file compatible
// with C# 5 so the Windows release job needs no additional SDK or NuGet feed.
using System;
using System.Diagnostics;
using System.IO;
using System.Security.Cryptography;
using System.Threading;
using Microsoft.Win32;

internal static class Updater
{
    internal enum Install { Portable, CurrentUser, AllUsers }

    private const string UninstallKey =
        @"Software\Microsoft\Windows\CurrentVersion\Uninstall\app.vynody.player_is1";

    private static bool Registered(RegistryKey hive, string directory)
    {
        using (var key = hive.OpenSubKey(UninstallKey))
        {
            if (key == null) return false;
            var location = key.GetValue("InstallLocation") as string;
            return !String.IsNullOrEmpty(location) && String.Equals(
                Path.GetFullPath(location).TrimEnd('\\'), directory,
                StringComparison.OrdinalIgnoreCase);
        }
    }

    internal static Install Detect(string directory)
    {
        if (!File.Exists(Path.Combine(directory, "Vynody.exe")))
            throw new InvalidDataException("Player missing");
        if (Registered(Registry.CurrentUser, directory)) return Install.CurrentUser;
        if (Registered(Registry.LocalMachine, directory)) return Install.AllUsers;
        // A copied or partially uninstalled Inno build is ambiguous.
        if (Directory.GetFiles(directory, "unins*.exe").Length != 0)
            throw new InvalidDataException("Unregistered installation");
        // Do not offer self-update for a read-only portable installation.
        var probe = Path.Combine(directory, Path.GetRandomFileName());
        using (new FileStream(probe, FileMode.CreateNew, FileAccess.Write,
            FileShare.None, 1, FileOptions.DeleteOnClose)) { }
        return Install.Portable;
    }

    private static string Kind(Install install)
    {
        return install == Install.Portable ? "portable" : "setup";
    }

    internal static void RunSetup(string package, string directory, Install install)
    {
        var previous = PortableUpdate.Inventory(directory);
        var start = new ProcessStartInfo(package)
        {
            UseShellExecute = true,
            WorkingDirectory = Path.GetDirectoryName(package),
            Arguments = "/SP- /VERYSILENT /NORESTART /NOCLOSEAPPLICATIONS /NORESTARTAPPLICATIONS " +
                (install == Install.AllUsers ? "/ALLUSERS" : "/CURRENTUSER") +
                " /DIR=\"" + directory + "\""
        };
        using (var setup = Process.Start(start))
        {
            setup.WaitForExit();
            if (setup.ExitCode != 0) throw new IOException("Setup failed: " + setup.ExitCode);
        }
        PortableUpdate.CleanAfterSetup(directory, previous);
    }

    private static void Apply(string[] args)
    {
        var restart = args[4] == "restart";
        if (!restart && args[4] != "exit") throw new InvalidDataException();
        using (var player = Process.GetProcessById(Int32.Parse(args[1])))
        {
            // Pin a handle now. The parent may exit as soon as it gets READY.
            if (player.Handle == IntPtr.Zero) throw new InvalidOperationException();
            var exe = player.MainModule.FileName;
            if (!String.Equals(Path.GetFileName(exe), "Vynody.exe", StringComparison.OrdinalIgnoreCase))
                throw new InvalidDataException("Unexpected parent");
            var directory = Path.GetDirectoryName(exe);
            var install = Detect(directory);
            if (Kind(install) != args[2]) throw new InvalidDataException("Installation changed");

            var package = Path.Combine(AppDomain.CurrentDomain.BaseDirectory,
                install == Install.Portable ? "update.zip" : "setup.exe");
            var pending = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "pending");
            // Keep this exact file locked against changes through installation.
            using (var stream = File.Open(package, FileMode.Open, FileAccess.Read, FileShare.Read))
            {
                using (var hash = SHA256.Create())
                {
                    var digest = BitConverter.ToString(hash.ComputeHash(stream)).Replace("-", "");
                    if (!String.Equals(args[3], digest, StringComparison.OrdinalIgnoreCase))
                        throw new InvalidDataException("Invalid update digest");
                }
                stream.Position = 0;
                Console.WriteLine("READY");
                Console.Out.Flush();
                // The parent creates this marker only after it has received
                // READY. A timeout, rejected handoff or crash must not install.
                if (!player.WaitForExit(60000) || player.ExitCode != 0 ||
                    !File.Exists(pending)) return;

                // Share the runner's mutex so a concurrent launch cannot load a
                // mix of old and new DLLs. A running player always wins.
                using (var mutex = new Mutex(false, @"Local\Vynody_SingleInstance_Mutex"))
                {
                    try
                    {
                        if (!mutex.WaitOne(0)) throw new IOException("Player already restarted");
                    }
                    catch (AbandonedMutexException) { /* The previous owner exited. */ }
                    try
                    {
                        if (install == Install.Portable)
                            PortableUpdate.Apply(stream, directory);
                        else
                            RunSetup(package, directory, install);
                        // Clear the marker before another player can acquire
                        // the mutex and inspect the previous update job.
                        File.Delete(pending);
                    }
                    finally { mutex.ReleaseMutex(); }
                }
            }
            try { File.Delete(package); }
            catch (IOException) { /* The next launch also cleans this job. */ }
            catch (UnauthorizedAccessException) { /* Cleanup can be retried. */ }
            if (restart)
            {
                Process.Start(new ProcessStartInfo(exe)
                {
                    UseShellExecute = false,
                    WorkingDirectory = directory
                });
            }
        }
    }

    private static int Main(string[] args)
    {
        try
        {
            if (args.Length == 1 && args[0] == "--detect")
            {
                Console.WriteLine(Kind(Detect(AppDomain.CurrentDomain.BaseDirectory.TrimEnd('\\'))));
            }
            else if (args.Length == 5 && args[0] == "--apply")
            {
                Apply(args);
            }
            else return 2;
            return 0;
        }
        catch (Exception error)
        {
            Console.Error.WriteLine(error.Message);
            return 1;
        }
    }
}
