using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Controls.Primitives;
using System.Windows.Input;

namespace ItemManager
{
    /// <summary>
    /// Provides autocomplete functionality for TextBox and ComboBox controls.
    /// Displays a popup with suggestions based on user input and allows completion with Tab key.
    /// </summary>
    public class AutocompleteHelper
    {
        private readonly TextBoxBase _textBox;
        private readonly Popup _popup;
        private readonly ListBox _suggestionList;
        private readonly Func<string, IEnumerable<string>> _getSuggestions;
        private bool _isProcessingTab = false;
        private bool _isComboBox = false;
        private ComboBox? _comboBox = null;

        /// <summary>
        /// Attaches autocomplete functionality to a TextBox control.
        /// </summary>
        /// <param name="textBox">The TextBox to attach autocomplete to</param>
        /// <param name="getSuggestions">Function that returns suggestions based on current input</param>
        public static void Attach(TextBox textBox, Func<string, IEnumerable<string>> getSuggestions)
        {
            new AutocompleteHelper(textBox, getSuggestions, false, null);
        }

        /// <summary>
        /// Attaches autocomplete functionality to an editable ComboBox control.
        /// </summary>
        /// <param name="comboBox">The editable ComboBox to attach autocomplete to</param>
        /// <param name="getSuggestions">Function that returns suggestions based on current input</param>
        public static void AttachToComboBox(ComboBox comboBox, Func<string, IEnumerable<string>> getSuggestions)
        {
            if (!comboBox.IsEditable)
            {
                throw new ArgumentException("ComboBox must be editable for autocomplete to work");
            }

            // Get the internal TextBox from the editable ComboBox
            comboBox.ApplyTemplate();
            var textBox = comboBox.Template?.FindName("PART_EditableTextBox", comboBox) as TextBox;
            if (textBox != null)
            {
                new AutocompleteHelper(textBox, getSuggestions, true, comboBox);
            }
        }

        private AutocompleteHelper(TextBoxBase textBox, Func<string, IEnumerable<string>> getSuggestions, bool isComboBox, ComboBox? comboBox)
        {
            _textBox = textBox;
            _getSuggestions = getSuggestions;
            _isComboBox = isComboBox;
            _comboBox = comboBox;

            // Create popup for suggestions
            _suggestionList = new ListBox
            {
                MaxHeight = 200,
                MinWidth = 200
            };

            _popup = new Popup
            {
                Child = _suggestionList,
                PlacementTarget = textBox,
                Placement = PlacementMode.Bottom,
                StaysOpen = false,
                IsOpen = false
            };

            // Wire up events
            _textBox.TextChanged += OnTextChanged;
            _textBox.PreviewKeyDown += OnPreviewKeyDown;
            _textBox.LostFocus += OnLostFocus;
            _suggestionList.MouseLeftButtonUp += OnSuggestionSelected;
        }

        private void OnTextChanged(object sender, TextChangedEventArgs e)
        {
            if (_isProcessingTab) return;

            string text = GetCurrentText();
            if (string.IsNullOrWhiteSpace(text) || text.Length < 1)
            {
                _popup.IsOpen = false;
                return;
            }

            var suggestions = _getSuggestions(text)?.Where(s => !string.IsNullOrEmpty(s)).ToList();
            
            if (suggestions != null && suggestions.Any())
            {
                _suggestionList.ItemsSource = suggestions;
                _suggestionList.SelectedIndex = 0;
                _popup.IsOpen = true;
            }
            else
            {
                _popup.IsOpen = false;
            }
        }

        private void OnPreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (!_popup.IsOpen)
            {
                return;
            }

            switch (e.Key)
            {
                case Key.Tab:
                    if (_suggestionList.SelectedItem != null)
                    {
                        CompleteWithSuggestion(_suggestionList.SelectedItem.ToString());
                        e.Handled = true;
                    }
                    break;

                case Key.Down:
                    if (_suggestionList.SelectedIndex < _suggestionList.Items.Count - 1)
                    {
                        _suggestionList.SelectedIndex++;
                        _suggestionList.ScrollIntoView(_suggestionList.SelectedItem);
                    }
                    e.Handled = true;
                    break;

                case Key.Up:
                    if (_suggestionList.SelectedIndex > 0)
                    {
                        _suggestionList.SelectedIndex--;
                        _suggestionList.ScrollIntoView(_suggestionList.SelectedItem);
                    }
                    e.Handled = true;
                    break;

                case Key.Enter:
                    if (_suggestionList.SelectedItem != null)
                    {
                        CompleteWithSuggestion(_suggestionList.SelectedItem.ToString());
                        e.Handled = true;
                    }
                    break;

                case Key.Escape:
                    _popup.IsOpen = false;
                    e.Handled = true;
                    break;
            }
        }

        private void OnSuggestionSelected(object sender, MouseButtonEventArgs e)
        {
            if (_suggestionList.SelectedItem != null)
            {
                CompleteWithSuggestion(_suggestionList.SelectedItem.ToString());
            }
        }

        private void OnLostFocus(object sender, RoutedEventArgs e)
        {
            // Delay closing to allow click on suggestion
            Application.Current.Dispatcher.BeginInvoke(new Action(() =>
            {
                if (!_suggestionList.IsMouseOver)
                {
                    _popup.IsOpen = false;
                }
            }), System.Windows.Threading.DispatcherPriority.Background);
        }

        private void CompleteWithSuggestion(string? suggestion)
        {
            if (string.IsNullOrEmpty(suggestion)) return;

            _isProcessingTab = true;
            
            if (_isComboBox && _comboBox != null)
            {
                _comboBox.Text = suggestion;
            }
            else if (_textBox is TextBox textBox)
            {
                textBox.Text = suggestion;
                textBox.CaretIndex = suggestion.Length;
            }

            _popup.IsOpen = false;
            _isProcessingTab = false;
        }

        private string GetCurrentText()
        {
            if (_isComboBox && _comboBox != null)
            {
                return _comboBox.Text ?? string.Empty;
            }
            else if (_textBox is TextBox textBox)
            {
                return textBox.Text ?? string.Empty;
            }
            return string.Empty;
        }
    }
}
