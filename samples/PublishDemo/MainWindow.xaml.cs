using System.Windows;

namespace PublishDemo;

public partial class MainWindow : Window
{
    public MainWindow()
    {
        InitializeComponent();
    }

    private void CloseWindow(object sender, RoutedEventArgs args)
    {
        Close();
    }
}
