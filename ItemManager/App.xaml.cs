using System.Configuration;
using System.Data;
using System.Windows;

namespace ItemManager
{
    /// <summary>
    /// Interaction logic for App.xaml
    ///
    /// This class represents the WPF application entry point. The XAML file
    /// `App.xaml` defines application-level resources (colors, brushes, styles)
    /// and the StartupUri. This partial class is intentionally minimal because
    /// WPF handles most application lifecycle behavior via XAML and the base
    /// `Application` implementation.
    ///
    /// Add application-wide initialization or unhandled-exception handling
    /// here if the app grows and requires global behavior (for example: global
    /// logging, telemetry initialization, dependency injection container setup,
    /// or centralized exception handling).
    /// </summary>
    public partial class App : Application
    {
        // NOTE: Keep this class light. If you need complex startup logic, consider
        // moving it into a separate bootstrapper class and call it from
        // App.OnStartup override to make unit testing easier.
    }

}
