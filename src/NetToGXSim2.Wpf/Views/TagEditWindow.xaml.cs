using System;
using System.Windows;
using System.Windows.Controls;
using NetToGXSim2.Core;

namespace NetToGXSim2.Wpf.Views
{
    public partial class TagEditWindow : Window
    {
        public OpcTagItem TagItem { get; private set; }

        public TagEditWindow(OpcTagItem? existingTag = null)
        {
            InitializeComponent();

            if (existingTag != null)
            {
                TagItem = existingTag.Clone();
                TxtHeaderTitle.Text = "EDIT OPC TAG";
                TxtTagName.Text = TagItem.TagName;
                TxtAddress.Text = TagItem.Address;
                TxtDescription.Text = TagItem.Description;
                ChkActive.IsChecked = TagItem.IsActive;

                foreach (ComboBoxItem item in CmbDataType.Items)
                {
                    if (item.Content.ToString()!.Equals(TagItem.DataType.ToString(), StringComparison.OrdinalIgnoreCase))
                    {
                        CmbDataType.SelectedItem = item;
                        break;
                    }
                }
            }
            else
            {
                TagItem = new OpcTagItem();
                TxtHeaderTitle.Text = "ADD NEW OPC TAG";
            }
        }

        private void BtnSave_Click(object sender, RoutedEventArgs e)
        {
            string name = TxtTagName.Text?.Trim() ?? "";
            string addr = TxtAddress.Text?.Trim() ?? "";

            if (string.IsNullOrWhiteSpace(name))
            {
                MessageBox.Show("Tag Name cannot be empty!", "Validation", MessageBoxButton.OK, MessageBoxImage.Warning);
                TxtTagName.Focus();
                return;
            }

            if (string.IsNullOrWhiteSpace(addr))
            {
                MessageBox.Show("Mitsubishi PLC address cannot be empty!", "Validation", MessageBoxButton.OK, MessageBoxImage.Warning);
                TxtAddress.Focus();
                return;
            }

            if (!OpcDaServerEngine.TryParseMitsubishiAddress(addr, out _, out _, out _))
            {
                MessageBox.Show(
                    $"Address '{addr}' is not recognized as a valid Mitsubishi FX PLC address!\n\n" +
                    "Please enter a valid Mitsubishi device address, for example:\n" +
                    " • X0 - X377 (Octal inputs, digits 0-7)\n" +
                    " • Y0 - Y377 (Octal outputs, digits 0-7)\n" +
                    " • M0 - M8191, S0 - S4095, SM0 - SM255\n" +
                    " • D0 - D8191, R0 - R6999, SD0 - SD255\n" +
                    " • Bit of Word: D0.0 - D0.15, R0.0 - R0.15\n" +
                    " • T0 - T255, TN0 - TN255, TS0 - TS255\n" +
                    " • C0 - C255, CN0 - CN255, CS0 - CS255\n" +
                    " • W0 - W7FFF, B0 - B1FFF (Hexadecimal)",
                    "Invalid Mitsubishi Address",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
                TxtAddress.Focus();
                return;
            }

            TagItem.TagName = name;
            TagItem.Address = addr;
            TagItem.Description = TxtDescription.Text?.Trim() ?? "";
            TagItem.IsActive = ChkActive.IsChecked ?? true;

            string selectedDt = (CmbDataType.SelectedItem as ComboBoxItem)?.Content?.ToString() ?? "Bool";
            if (Enum.TryParse(selectedDt, true, out OpcDataType dt))
            {
                TagItem.DataType = dt;
            }

            DialogResult = true;
            Close();
        }

        private void BtnCancel_Click(object sender, RoutedEventArgs e)
        {
            DialogResult = false;
            Close();
        }
    }
}
