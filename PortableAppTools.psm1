function New-PortableShortcut {
    <#
    .SYNOPSIS
        Registers a portable app: creates a Start Menu shortcut and adds an
        App Paths registry entry so the exe can be launched by name (Win+R, etc).

    .PARAMETER Name
        Display name for the app (used for the shortcut filename and Start Menu label).

    .PARAMETER ExePath
        Full path to the executable.

    .PARAMETER Args
        Optional arguments to pass when launched via the shortcut.

    .PARAMETER IconPath
        Optional path to an .ico/.exe to pull the icon from (defaults to ExePath itself).

    .PARAMETER SkipAppPaths
        Skip the App Paths registration if you only want the shortcut.

    .EXAMPLE
        New-PortableShortcut -Name "Foo" -ExePath "C:\Programs\Foo\foo.exe"

    .EXAMPLE
        New-PortableShortcut -Name "Bar" -ExePath "C:\Programs\Bar\bar.exe" -Args "--flag"
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [ValidateScript({ Test-Path $_ })]
        [string]$ExePath,

        [string]$Args = "",

        [string]$IconPath,

        [switch]$SkipAppPaths
    )

    $ExePath = (Resolve-Path $ExePath).Path
    $exeFileName = Split-Path $ExePath -Leaf
    $exeDir = Split-Path $ExePath -Parent

    if (-not $IconPath) { $IconPath = $ExePath }

    # --- Start Menu shortcut ---
    $startMenuDir = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
    $shortcutPath = Join-Path $startMenuDir "$Name.lnk"

    $wshShell = New-Object -ComObject WScript.Shell
    $shortcut = $wshShell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $ExePath
    $shortcut.WorkingDirectory = $exeDir
    $shortcut.IconLocation = $IconPath
    if ($Args) { $shortcut.Arguments = $Args }
    $shortcut.Save()

    Write-Host "Shortcut created: $shortcutPath" -ForegroundColor Green

    # --- App Paths registration (Win+R / shell launch by name) ---
    if (-not $SkipAppPaths) {
        $appPathsKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths\$exeFileName"

        New-Item -Path $appPathsKey -Force | Out-Null
        Set-ItemProperty -Path $appPathsKey -Name "(Default)" -Value $ExePath
        Set-ItemProperty -Path $appPathsKey -Name "Path" -Value $exeDir

        Write-Host "App Paths registered: $exeFileName -> $ExePath" -ForegroundColor Green
        Write-Host "You can now launch it via Win+R -> $exeFileName" -ForegroundColor Cyan
    }
}

function Remove-PortableShortcut {
    <#
    .SYNOPSIS
        Removes a portable app's Start Menu shortcut and App Paths registry entry
        (the reverse of New-PortableShortcut), with optional folder deletion.

    .PARAMETER Name
        Display name used when the shortcut was created (matches the .lnk filename).

    .PARAMETER ExeFileName
        The exe filename used for the App Paths entry (e.g. "foo.exe").
        Only needed if you want the registry entry removed too.

    .PARAMETER SkipAppPaths
        Skip App Paths removal if you only want the shortcut removed.

    .PARAMETER DeleteFolder
        Path to the app's install folder (e.g. "C:\Programs\Foo"). If provided,
        prompts for confirmation before deleting the entire folder.

    .EXAMPLE
        Remove-PortableShortcut -Name "Foo" -ExeFileName "foo.exe"

    .EXAMPLE
        Remove-PortableShortcut -Name "Foo" -ExeFileName "foo.exe" -DeleteFolder "C:\Programs\Foo"
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [string]$ExeFileName,

        [switch]$SkipAppPaths,

        [string]$DeleteFolder
    )

    # --- Remove Start Menu shortcut ---
    $startMenuDir = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"
    $shortcutPath = Join-Path $startMenuDir "$Name.lnk"

    if (Test-Path $shortcutPath) {
        Remove-Item $shortcutPath -Force
        Write-Host "Shortcut removed: $shortcutPath" -ForegroundColor Green
    } else {
        Write-Host "No shortcut found at: $shortcutPath" -ForegroundColor Yellow
    }

    # --- Remove App Paths registration ---
    if (-not $SkipAppPaths) {
        if (-not $ExeFileName) {
            Write-Host "No -ExeFileName provided; skipping App Paths removal. Pass -ExeFileName to also clean up the registry entry." -ForegroundColor Yellow
        } else {
            $appPathsKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths\$ExeFileName"

            if (Test-Path $appPathsKey) {
                Remove-Item $appPathsKey -Force
                Write-Host "App Paths entry removed: $ExeFileName" -ForegroundColor Green
            } else {
                Write-Host "No App Paths entry found for: $ExeFileName" -ForegroundColor Yellow
            }
        }
    }

    # --- Optional folder deletion (with confirmation) ---
    if ($DeleteFolder) {
        if (-not (Test-Path $DeleteFolder)) {
            Write-Host "Folder not found: $DeleteFolder" -ForegroundColor Yellow
        } else {
            $resolvedFolder = (Resolve-Path $DeleteFolder).Path
            Write-Host ""
            Write-Host "About to permanently delete: $resolvedFolder" -ForegroundColor Red
            $confirmation = Read-Host "Type 'yes' to confirm deletion"

            if ($confirmation -eq "yes") {
                Remove-Item $resolvedFolder -Recurse -Force
                Write-Host "Folder deleted: $resolvedFolder" -ForegroundColor Green
            } else {
                Write-Host "Folder deletion skipped." -ForegroundColor Yellow
            }
        }
    }
}

Export-ModuleMember -Function New-PortableShortcut, Remove-PortableShortcut