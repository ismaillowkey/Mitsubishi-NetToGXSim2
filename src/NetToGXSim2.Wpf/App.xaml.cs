using System;
using System.Diagnostics;
using System.Linq;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows;

namespace NetToGXSim2.Wpf
{
    public partial class App : Application
    {
        private const string MutexName = @"Global\NetToGXSim2_SingleInstance_Mutex";
        private Mutex? _mutex;
        private bool _isPrimaryInstance;

        [DllImport("user32.dll")]
        private static extern bool SetForegroundWindow(IntPtr hWnd);

        [DllImport("user32.dll")]
        private static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

        [DllImport("user32.dll")]
        private static extern bool IsIconic(IntPtr hWnd);

        private const int SW_RESTORE = 9;
        private const int SW_SHOW = 5;

        public App()
        {
            DispatcherUnhandledException += (s, e) =>
            {
                try
                {
                    string logPath = System.IO.Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "startup.log");
                    System.IO.File.AppendAllText(logPath, $"[{DateTime.Now:HH:mm:ss.fff}] DISPATCHER EXCEPTION: {e.Exception}\n");
                }
                catch { }
            };
            AppDomain.CurrentDomain.UnhandledException += (s, e) =>
            {
                try
                {
                    string logPath = System.IO.Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "startup.log");
                    System.IO.File.AppendAllText(logPath, $"[{DateTime.Now:HH:mm:ss.fff}] APPDOMAIN EXCEPTION: {e.ExceptionObject}\n");
                }
                catch { }
            };
        }

        protected override void OnStartup(StartupEventArgs e)
        {
            // Initialize COM Security early for out-of-process COM / OPC DA Classic clients
            NetToGXSim2.Core.OpcRegistryHelper.InitializeComSecurity();

            bool isComEmbedding = false;
            if (e.Args != null && e.Args.Length > 0)
            {
                foreach (var a in e.Args)
                {
                    string lower = a.ToLowerInvariant();
                    if (lower.Contains("embedding") || lower.Contains("automation"))
                    {
                        isComEmbedding = true;
                        break;
                    }
                }
            }

            // Handle COM Registration CLI arguments (/regserver, /unregserver) without GUI
            if (e.Args != null && e.Args.Length > 0)
            {
                string arg = e.Args[0].ToLowerInvariant();
                if (arg == "/regserver" || arg == "-regserver" || arg == "--register-opc" || arg == "/register")
                {
                    string exe = NetToGXSim2.Core.OpcRegistryHelper.ResolveCurrentExe(System.Diagnostics.Process.GetCurrentProcess().MainModule?.FileName ?? "");
                    NetToGXSim2.Core.OpcRegistryHelper.RegisterServer(exe, out _);
                    Shutdown(0);
                    return;
                }
                if (arg == "/unregserver" || arg == "-unregserver" || arg == "--unregister-opc" || arg == "/unregister")
                {
                    NetToGXSim2.Core.OpcRegistryHelper.UnregisterServer(out _);
                    Shutdown(0);
                    return;
                }
            }

            try
            {
                _mutex = new Mutex(true, MutexName, out _isPrimaryInstance);
            }
            catch (AbandonedMutexException)
            {
                // Mutex was abandoned by previous instance crash - this instance is now primary
                _isPrimaryInstance = true;
            }
            catch (Exception)
            {
                // Fallback to local mutex in restricted environments
                try
                {
                    _mutex = new Mutex(true, @"NetToGXSim2_SingleInstance_Mutex", out _isPrimaryInstance);
                }
                catch (AbandonedMutexException)
                {
                    _isPrimaryInstance = true;
                }
                catch
                {
                    _isPrimaryInstance = true;
                }
            }

            if (!_isPrimaryInstance)
            {
                if (isComEmbedding)
                {
                    Shutdown(0);
                    return;
                }

                BringExistingInstanceToFront();

                MessageBox.Show(
                    "NetToGXSim2 is already running!\nOnly one instance of NetToGXSim2 can run at a time.",
                    "Error - NetToGXSim2",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);

                Shutdown();
                return;
            }

            base.OnStartup(e);

            // Auto-detect if OPC DA Server is already in registry; if not, auto-add into registry!
            EnsureOpcServerRegistered();

            var mainWindow = new Views.MainWindow();
            mainWindow.Show();
        }

        private static void EnsureOpcServerRegistered()
        {
            try
            {
                string currentExe = NetToGXSim2.Core.OpcRegistryHelper.ResolveCurrentExe(System.Diagnostics.Process.GetCurrentProcess().MainModule?.FileName ?? "");
                if (string.IsNullOrEmpty(currentExe) || !System.IO.File.Exists(currentExe))
                    return;

                // Check if already registered in Windows HKLM with correct path
                if (NetToGXSim2.Core.OpcRegistryHelper.IsRegisteredInHklm(currentExe))
                    return;

                // Not registered or path changed: Auto-add to registry!
                bool isAdmin = false;
                try
                {
                    using (var identity = System.Security.Principal.WindowsIdentity.GetCurrent())
                    {
                        var principal = new System.Security.Principal.WindowsPrincipal(identity);
                        isAdmin = principal.IsInRole(System.Security.Principal.WindowsBuiltInRole.Administrator);
                    }
                }
                catch { }

                if (isAdmin)
                {
                    // Running as Administrator, directly register into HKLM
                    NetToGXSim2.Core.OpcRegistryHelper.RegisterServer(currentExe, out _);
                }
                else
                {
                    // Not running as Administrator, prompt UAC elevation once so HKLM gets registered
                    try
                    {
                        var psi = new ProcessStartInfo
                        {
                            FileName = currentExe,
                            Arguments = "/regserver",
                            Verb = "runas",
                            UseShellExecute = true,
                            WindowStyle = ProcessWindowStyle.Hidden
                        };
                        var proc = Process.Start(psi);
                        proc?.WaitForExit(5000);
                    }
                    catch
                    {
                        // Fallback to current user registry if UAC prompt was dismissed
                        NetToGXSim2.Core.OpcRegistryHelper.RegisterServer(currentExe, out _);
                    }
                }
            }
            catch { }
        }

        private static void BringExistingInstanceToFront()
        {
            try
            {
                var current = Process.GetCurrentProcess();
                var existingProcess = Process.GetProcessesByName(current.ProcessName)
                    .FirstOrDefault(p => p.Id != current.Id);

                if (existingProcess != null && existingProcess.MainWindowHandle != IntPtr.Zero)
                {
                    IntPtr handle = existingProcess.MainWindowHandle;
                    if (IsIconic(handle))
                    {
                        ShowWindow(handle, SW_RESTORE);
                    }
                    else
                    {
                        ShowWindow(handle, SW_SHOW);
                    }
                    SetForegroundWindow(handle);
                }
            }
            catch
            {
                // Ignore any error when focusing existing window
            }
        }

        protected override void OnExit(ExitEventArgs e)
        {
            if (_isPrimaryInstance && _mutex != null)
            {
                try
                {
                    _mutex.ReleaseMutex();
                }
                catch { }
                _mutex.Dispose();
                _mutex = null;
            }
            base.OnExit(e);
        }
    }
}
