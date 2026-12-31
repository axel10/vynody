using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;

internal static class PortableUpdate
{
    private static readonly string[] Required = {
        "Vynody.exe", "VynodyUpdater.exe", "flutter_windows.dll", @"data\app.so", @"data\icudtl.dat"
    };

    // Portable users may keep other files beside the app. Only touch files in
    // the new package or explicitly recorded by a previous build.
    private static string RelativePath(string name)
    {
        var relative = name.Replace('/', '\\');
        foreach (var part in relative.Split('\\'))
        {
            if (part.Length == 0 || part.EndsWith(".") || part.EndsWith(" ") ||
                part.IndexOfAny(Path.GetInvalidFileNameChars()) >= 0)
                throw new InvalidDataException("Invalid package path");
        }
        if (relative.StartsWith(@"data\", StringComparison.OrdinalIgnoreCase) ||
            (!relative.Contains(@"\") && relative.EndsWith(".dll", StringComparison.OrdinalIgnoreCase)) ||
            relative == "Vynody.exe" || relative == "VynodyUpdater.exe")
            return relative;
        throw new InvalidDataException("Unexpected package file");
    }

    private static void CheckTarget(string root, string relative)
    {
        var path = root;
        foreach (var part in relative.Split('\\'))
        {
            path = Path.Combine(path, part);
            if ((Directory.Exists(path) || File.Exists(path)) &&
                (File.GetAttributes(path) & FileAttributes.ReparsePoint) != 0)
                throw new InvalidDataException("Linked install path");
        }
    }

    internal static HashSet<string> Inventory(string root)
    {
        var files = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        const string name = @"data\vynody-files.txt";
        CheckTarget(root, name);
        var manifest = Path.Combine(root, name);
        if (!File.Exists(manifest)) return files;
        foreach (var line in File.ReadLines(manifest))
        {
            if (line.Length == 0) continue;
            var path = RelativePath(line);
            if (files.Count >= 10000 || (!path.Contains(@"\") &&
                !path.EndsWith(".dll", StringComparison.OrdinalIgnoreCase)))
                throw new InvalidDataException("Invalid package inventory");
            files.Add(path);
        }
        return files;
    }

    // Inno overwrites the files it ships, but a removed plugin can otherwise
    // survive an upgrade. Never prune when there is no new inventory.
    internal static void CleanAfterSetup(string root, HashSet<string> previous)
    {
        var installed = Inventory(root);
        if (!installed.Contains(@"data\app.so") || !installed.Contains("flutter_windows.dll"))
            return;
        previous.ExceptWith(installed);
        foreach (var path in previous)
        {
            CheckTarget(root, path);
            try { File.Delete(Path.Combine(root, path)); }
            catch (UnauthorizedAccessException) { /* An all-users install may be protected. */ }
            catch (IOException) { /* Locked files must not prevent a relaunch. */ }
        }
    }

    private static HashSet<string> Extract(Stream package, string stage)
    {
        var files = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        using (var archive = new ZipArchive(package, ZipArchiveMode.Read, true))
        {
            long remaining = 1024L * 1024 * 1024;
            foreach (var entry in archive.Entries)
            {
                if (entry.Name.Length == 0) continue;
                var relative = RelativePath(entry.FullName);
                remaining -= entry.Length;
                if (!files.Add(relative) || remaining < 0 || files.Count > 10000)
                    throw new InvalidDataException("Invalid package contents");
                var dest = Path.Combine(stage, relative);
                Directory.CreateDirectory(Path.GetDirectoryName(dest));
                entry.ExtractToFile(dest);
            }
        }
        if (!files.IsSupersetOf(Required))
            throw new InvalidDataException("Incomplete Windows package");
        return files;
    }

    internal static void Apply(Stream package, string root)
    {
        var work = Path.Combine(root, ".vynody-update-" + Guid.NewGuid().ToString("N"));
        var stage = Path.Combine(work, "new");
        var backup = Path.Combine(work, "old");
        var undo = new Stack<Action>();
        var keepBackup = false;
        try
        {
            Directory.CreateDirectory(stage);
            var files = Extract(package, stage);
            var changes = new HashSet<string>(files, StringComparer.OrdinalIgnoreCase);
            changes.UnionWith(Inventory(root));

            foreach (var path in changes) CheckTarget(root, path);
            foreach (var path in changes)
            {
                var dest = Path.Combine(root, path);
                if (File.Exists(dest))
                {
                    var old = Path.Combine(backup, path);
                    Directory.CreateDirectory(Path.GetDirectoryName(old));
                    File.Move(dest, old);
                    undo.Push(() => File.Move(old, dest));
                }
                if (files.Contains(path))
                {
                    Directory.CreateDirectory(Path.GetDirectoryName(dest));
                    File.Move(Path.Combine(stage, path), dest);
                    undo.Push(() => File.Delete(dest));
                }
            }
        }
        catch
        {
            while (undo.Count > 0)
            {
                try { undo.Pop()(); }
                catch { keepBackup = true; }
            }
            throw;
        }
        finally
        {
            // Never delete a backup if a second I/O failure prevented rollback.
            if (!keepBackup && Directory.Exists(work)) Directory.Delete(work, true);
        }
    }
}
