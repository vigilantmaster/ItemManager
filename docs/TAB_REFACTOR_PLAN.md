# Tab Refactor Tracking

## Summary
We plan to split `MainWindow.xaml` into separate UserControls per tab to reduce file size and improve maintainability.

## Completed
- Added automatic webcam switching on camera selection (CboCameras_SelectionChanged).
- Updated help documentation (HELP_TAB_COMPLETE.md) to remove OCR references, adjust quick start, and troubleshooting.
- Committed and pushed changes to branch `UI_Improvements`.

## Planned Refactor Steps
1. Create `Views/SubmitItemTab.xaml` UserControl.
2. Create `Views/ViewItemsTab.xaml` UserControl.
3. Create `Views/ToolsTab.xaml` UserControl.
4. Create `Views/HelpTab.xaml` UserControl.
5. Move corresponding XAML chunks from `MainWindow.xaml` into each UserControl.
6. Expose needed interaction points via public methods/properties/events (e.g. for loading items, resetting form, starting/stopping webcam).
7. Replace `TabItem` bodies in `MainWindow.xaml` with instances of the new UserControls.
8. Adjust code-behind in partial classes to reference UserControl members (or better: introduce thin MVVM-style view-model bridging if minimal).
9. Test all workflows: submit item, edit item, delete item, cropping, backup, migration, path fixing, diagnostics, help tab display.
10. Update documentation after refactor.

## Considerations
- Minimize breaking changes by keeping control names accessible via properties on the UserControls.
- Preserve existing partial class logic temporarily; migrate incrementally.
- Ensure webcam disposal and event detachment works when switching tabs.
- Keep styles and resources centralized in `App.xaml` or resource dictionaries (extract from `MainWindow.xaml` later).

## Potential Issues / Watch List
- Direct field references (e.g. `ImgPreview`, `ItemsDataGrid`) will break once moved; solve by wrapping in properties or methods.
- Event handlers defined in `MainWindow` referencing moved controls need rewire.
- Crop and scan mode state flags live in `MainWindow`; may relocate into SubmitItemTab control.
- Threading logic for webcam frames must not access disposed controls after tab switch.
- Sequence for editing items sets tab index; will need a callback from `ViewItemsTab` to `MainWindow` to trigger editing in `SubmitItemTab`.

## Next Actions
- Implement UserControl for Submit tab first (highest coupling) and introduce interface `ISubmitItemView` for interactions.
- Create light service or helper to manage cross-tab operations (e.g. edit item).

## Rollback Plan
If refactor causes instability:
- Revert to current commit using `git revert <commit-sha>` or checkout previous revision.
- Keep backup branch `UI_Improvements_before_split` before large changes.

## TODO Checklist
- [ ] Extract Submit tab into UserControl
- [ ] Expose required webcam + submit APIs
- [ ] Update MainWindow to host SubmitItemTab control
- [ ] Validate submit & crop functionality
- [ ] Extract View Items tab
- [ ] Rewire edit/delete callbacks
- [ ] Extract Tools tab
- [ ] Extract Help tab
- [ ] Move common styles to ResourceDictionary
- [ ] Update docs and remove obsolete references

## Log
(append entries below as work progresses)
- 2024-11-28: Plan file created; initial features committed.
