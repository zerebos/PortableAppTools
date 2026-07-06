@{
    RootModule        = 'PortableAppTools.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = 'd694d083-2a0d-4a72-aa52-b0cb3e4898c4'
    Author            = 'Zack'
    Description       = 'Utilities for registering and removing portable Windows apps (Start Menu shortcuts + App Paths registry entries).'
    PowerShellVersion = '5.1'
    FunctionsToExport = @('New-PortableShortcut', 'Remove-PortableShortcut')
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
}