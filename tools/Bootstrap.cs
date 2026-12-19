using System;
using System.Diagnostics;
using System.IO;

internal static class Bootstrap
{
    private static int Main(string[] args)
    {
        string mode = null, game = null, data = null;
        for (int i = 0; i < args.Length; i++)
        {
            string arg = args[i];
            if (arg == "--prepare" || arg == "--play") mode = arg;
            else if (arg.StartsWith("--game=")) game = arg.Substring(7);
            else if (arg.StartsWith("--data=")) data = arg.Substring(7);
            else { Console.Error.WriteLine("Unknown argument: " + arg); return 2; }
        }
        if (mode == null || String.IsNullOrEmpty(game) || String.IsNullOrEmpty(data)) return 2;
        string root = AppDomain.CurrentDomain.BaseDirectory;
        var info = new ProcessStartInfo("powershell.exe",
            "-NoLogo -NoProfile -ExecutionPolicy Bypass -File \"" +
            Path.Combine(root, "tools", "Session.ps1") + "\"");
        info.UseShellExecute = false;
        info.EnvironmentVariables.Remove("PSModulePath");
        info.EnvironmentVariables["CPOR_MODE"] = mode;
        info.EnvironmentVariables["CPOR_GAME"] = Path.GetFullPath(game);
        info.EnvironmentVariables["CPOR_DATA"] = Path.GetFullPath(data);
        try
        {
            using (Process child = Process.Start(info))
            {
                child.WaitForExit();
                return child.ExitCode;
            }
        }
        catch (Exception error) { Console.Error.WriteLine(error.Message); return 1; }
    }
}
