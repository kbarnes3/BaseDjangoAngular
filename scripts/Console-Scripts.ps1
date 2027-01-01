. $PSScriptRoot\Invoke-Fabric.ps1

Set-Item function:global:Invoke-Manage {
    param([switch]$Async)
    . $PSScriptRoot\Invoke-Manage.ps1 -Async:$Async @args
} -Force

Set-Item function:global:Invoke-Npm {
    param([switch]$Async, $NpmArgs)
    . $PSScriptRoot\Invoke-Npm.ps1 -Async:$Async $NpmArgs
} -Force

Set-Item function:global:Invoke-Ng {
    param([switch]$Async)
    . $PSScriptRoot\Invoke-Ng.ps1 -Async:$Async @args
} -Force

Set-Item function:global:Start-Angular {
    $npmArgs = @("start", "--", "--open")
    Invoke-Npm -Async $npmArgs
} -Force

Set-Item function:global:Start-Django {
    Invoke-Manage -Async runserver
} -Force

Set-Item function:global:Start-Server {
    param(
        [switch]$Async,
        [switch]$OpenBrowser
    )
    $npmArgs = @("start")
    if ($OpenBrowser) {
        $npmArgs += "--"
        $npmArgs += "--open"
    }

    $project_root = Split-Path $PSScriptRoot
    $backend_dir = Join-Path $project_root "back"
    $node_root = Join-Path $project_root "front"
    # cmd /k keeps the window open so any startup errors stay readable
    $django = Start-Process cmd.exe -ArgumentList "/k", "..\.venv\Scripts\python.exe manage.py runserver" -WorkingDirectory $backend_dir -PassThru

    if ($Async) {
        Invoke-Npm -Async $npmArgs
        return
    }

    Push-Location $node_root
    try {
        # Bypass npm.cmd, since its "Terminate batch job (Y/N)?" prompt on Ctrl+C would delay the cleanup below
        $npm_cli = Join-Path (& npm.cmd root --global) "npm\bin\npm-cli.js"
        & node.exe $npm_cli @npmArgs
    }
    finally {
        Pop-Location
        # Stop the whole process tree, since runserver's autoreloader runs as a descendant of the window
        if (-not $django.HasExited) {
            & taskkill.exe /PID $django.Id /T /F | Out-Null
        }
    }
} -Force

Set-Item function:global:Update-DevEnvironment {
    param([switch]$Verbose)
    . $PSScriptRoot\Update.ps1 -Verbose:$Verbose
} -Force

Set-Item function:global:Upgrade-Requirements {
    Push-Location $PSScriptRoot\..
    & uv lock --upgrade
    & uv sync
    Pop-Location
    Write-Host 'uv.lock updated and environment synced.'
}
