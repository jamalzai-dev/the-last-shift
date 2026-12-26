# Working on The Last Shift

- Read the current task and `docs/PROGRESS.md` first. Keep changes within that task. Preserve user edits and existing project settings.
- Use Godot 4.8 Stable, typed GDScript and small editor-readable scenes. Use one world unit per metre. Add folders only when needed.
- Keep movement in the player scene and its controller. Use named Input Map actions for movement. Keep tuning values in the Inspector.
- Target Windows 11 x64 and Iris Xe. Start with Mobile. Keep the $0 budget and record any new asset sources and licenses in `docs/ASSET_LICENSES.md`.
- Keep Godot source metadata such as `.gd.uid` and `.import`. Exclude `.godot/` and local builds. Check for Git and Godot before relying on PATH.
- Update progress and the changelog with actual results. Keep desktop playtests separate from automated checks. Use the status key in `docs/PROGRESS.md`.

## Local checks

Run from the project root in PowerShell. Adjust the executable path on other machines. Check the output for errors and warnings as well as exit codes.

```powershell
$godot = 'D:\Softwares\godot\Godot_v4.8-stable_win64_console.exe'
& $godot --version
& $godot --headless --path . --import
& $godot --headless --path . --script res://scripts/player/player_controller.gd --check-only
& $godot --headless --path . --quit-after 120
```

Use the README playtest for controls, visual quality and frame rate.
