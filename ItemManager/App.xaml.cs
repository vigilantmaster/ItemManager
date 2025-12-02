using System.Configuration;
using System.Data;
using System.Windows;
using System.Windows.Threading;
using System;

namespace ItemManager
{
    /// <summary>
    /// Interaction logic for App.xaml
    ///
    /// This class represents the WPF application entry point. The XAML file
    /// `App.xaml` defines application-level resources (colors, brushes, styles)
    /// and the StartupUri. This partial class handles unhandled exceptions
    /// to prevent silent crashes.
    /// </summary>
    public partial class App : Application
    {
        protected override void OnStartup(StartupEventArgs e)
        {
            base.OnStartup(e);
            
            // Handle unhandled exceptions on UI thread
            this.DispatcherUnhandledException += App_DispatcherUnhandledException;
            
            // Handle unhandled exceptions on background threads
            AppDomain.CurrentDomain.UnhandledException += CurrentDomain_UnhandledException;
            
            System.Diagnostics.Debug.WriteLine("[App] Exception handlers registered");
        }

        private void App_DispatcherUnhandledException(object sender, DispatcherUnhandledExceptionEventArgs e)
        {
            string errorMessage = $"An unexpected error occurred:\n\n{e.Exception.Message}\n\nThe application will try to continue.";
            
            System.Diagnostics.Debug.WriteLine($"[App] Unhandled UI exception: {e.Exception.Message}");
            System.Diagnostics.Debug.WriteLine($"[App] Stack trace: {e.Exception.StackTrace}");
            
            MessageBox.Show(
                errorMessage,
                "Application Error",
                MessageBoxButton.OK,
                MessageBoxImage.Error);
            
            // Mark as handled to prevent crash
            e.Handled = true;
        }

        private void CurrentDomain_UnhandledException(object sender, UnhandledExceptionEventArgs e)
        {
            var exception = e.ExceptionObject as Exception;
            string errorMessage = exception != null 
                ? $"A critical error occurred:\n\n{exception.Message}\n\nThe application will now close."
                : "A critical error occurred. The application will now close.";
            
            System.Diagnostics.Debug.WriteLine($"[App] Unhandled domain exception: {exception?.Message}");
            System.Diagnostics.Debug.WriteLine($"[App] Stack trace: {exception?.StackTrace}");
            
            MessageBox.Show(
                errorMessage,
                "Critical Error",
                MessageBoxButton.OK,
                MessageBoxImage.Error);
        }
    }
}
