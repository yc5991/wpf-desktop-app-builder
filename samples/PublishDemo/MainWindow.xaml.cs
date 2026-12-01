using System.Windows;

namespace PublishDemo;

public partial class MainWindow : Window
{
    public MainWindow()
    {
        InitializeComponent();
        if (Environment.GetCommandLineArgs().Contains("--verify-window"))
        {
            Loaded += (_, _) => Application.Current.Shutdown(
                Title == "WPF Publish Demo" && IsLoaded && Content is not null ? 0 : 1);
        }
    }

    private void CloseWindow(object sender, RoutedEventArgs args)
    {
        Close();
    }
}
