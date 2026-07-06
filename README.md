# PortableAppTools

PowerShell module for registering/removing portable Windows apps: Start Menu
shortcuts + `App Paths` registry entries (Win+R launch by name), with an
optional confirmed folder-delete on removal.

## Functions

- `New-PortableShortcut -Name <string> -ExePath <path> [-Args <string>] [-IconPath <path>] [-SkipAppPaths]`
- `Remove-PortableShortcut -Name <string> [-ExeFileName <string>] [-SkipAppPaths] [-DeleteFolder <path>]`

Run `Get-Help New-PortableShortcut -Full` (or `Remove-PortableShortcut`) after
importing for full parameter docs and examples.

## Install (as an auto-loading module)

PowerShell auto-discovers modules placed under `$env:PSModulePath` — no
`Import-Module` or profile edits needed once it's there.

1. Find your user modules path (usually the first user-writable one):
   ```powershell
   $env:PSModulePath -split ';'
   # Typically: C:\Users\<you>\Documents\PowerShell\Modules   (PS 7+)
   #        or: C:\Users\<you>\Documents\WindowsPowerShell\Modules  (PS 5.1)
   ```

2. Clone this repo somewhere normal (e.g. alongside your other repos), then
   symlink it into the modules folder so PowerShell finds it while your
   working copy stays wherever you keep git repos:
   ```powershell
   git clone <repo-url> C:\path\to\repos\PortableAppTools

   # Requires admin, or Developer Mode enabled for non-admin symlinks:
   New-Item -ItemType SymbolicLink `
     -Path "$env:USERPROFILE\Documents\PowerShell\Modules\PortableAppTools" `
     -Target "C:\path\to\repos\PortableAppTools"
   ```

   Alternatively, just clone directly into the modules folder if you don't
   need the working copy elsewhere.

3. Open a new shell and confirm it's picked up:
   ```powershell
   Get-Command New-PortableShortcut
   ```

## Usage

```powershell
New-PortableShortcut -Name "Foo" -ExePath "C:\Programs\Foo\foo.exe"

Remove-PortableShortcut -Name "Foo" -ExeFileName "foo.exe" -DeleteFolder "C:\Programs\Foo"
```

## Notes

- Everything operates under `HKCU`, so no admin/UAC prompt for shortcut or
  registry operations.
- `App Paths` entries are keyed by exe filename, not full path — two portable
  apps shipping the same exe name (e.g. `app.exe`) will collide. Rare in
  practice for a handful of tools, but worth knowing.
- `-DeleteFolder` requires typing `yes` explicitly (not `y`) before deleting,
  since it's the one irreversible step here.