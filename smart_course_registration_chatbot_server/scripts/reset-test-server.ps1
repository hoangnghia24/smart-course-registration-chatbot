<#
.SYNOPSIS
Recreate a disposable test database and migration, seed it, then run the server.
.DESCRIPTION
Every invocation deletes smart_course_registration_chatbot_reset_test on the
dedicated Docker Compose service (localhost:9092), recreates it and seeds the
full sample data set (lib/src/services/seed/app_seed.dart). A server left
running by an earlier reset is stopped first. The development database and
tracked migrations are kept.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$resetServerDirectory = Split-Path -Parent $PSScriptRoot
$resetRepoDirectory = Split-Path -Parent $resetServerDirectory
$resetRoot = [IO.Path]::GetFullPath((Join-Path $resetServerDirectory '.dart_tool/reset-test'))
$resetComposeFile = Join-Path $resetServerDirectory 'docker-compose.reset-test.yaml'
$resetDatabase = 'smart_course_registration_chatbot_reset_test'
$resetPort = 9092
$resetComposeArgs = @('--project-name', 'scrc-reset-test', '--file', $resetComposeFile)
$resetEnvironment = @{}
Get-ChildItem Env: | ForEach-Object { $resetEnvironment[$_.Name] = $_.Value }
$resetLock = $null
$resetLocationPushed = $false

function Invoke-ResetCommand {
    param([string] $Command, [string[]] $Arguments)
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Command failed with exit code $LASTEXITCODE. Reset stopped."
    }
}

function Write-ResetText {
    param([string] $Path, [string] $Content)
    [IO.File]::WriteAllText($Path, $Content, [Text.UTF8Encoding]::new($false))
}

try {
    if (-not (Test-Path -LiteralPath $resetComposeFile -PathType Leaf)) {
        throw "Missing reset Compose file: $resetComposeFile. Restore docker-compose.reset-test.yaml in the server directory together with this script. No database has been reset."
    }
    foreach ($command in @('dart', 'serverpod', 'docker')) {
        $null = Get-Command $command -ErrorAction Stop
    }
    $resetPackageFile = Join-Path $resetRepoDirectory '.dart_tool/package_config.json'
    if (-not (Test-Path -LiteralPath $resetPackageFile)) {
        throw 'Run dart pub get in the repository before resetting the test server.'
    }

    . (Join-Path $PSScriptRoot 'load-env.ps1')
    foreach ($name in @('POSTGRES_PASSWORD', 'SEED_ADMIN_PASSWORD', 'SEED_LECTURER_PASSWORD', 'SEED_STUDENT_PASSWORD')) {
        $value = [Environment]::GetEnvironmentVariable($name, 'Process')
        if (-not $value -or ($name.StartsWith('SEED_') -and $value.Length -lt 16)) {
            throw "Set $name in .env before resetting (seed passwords need 16+ characters)."
        }
    }
    # Validate without printing interpolated secrets or changing any containers.
    Invoke-ResetCommand -Command 'docker' -Arguments (@('compose') + $resetComposeArgs + @('config', '--quiet'))
    # These are the ports the development Flutter client already uses.
    # A server left running by an earlier reset (started from the reset
    # workspace) is stopped automatically; any other backend must be stopped
    # by hand, so a development server is never killed.
    $resetWorkspaceMarker = [IO.Path]::Combine('.dart_tool', 'reset-test')
    foreach ($port in @(8080, 8081, 8082)) {
        $listeners = @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue)
        foreach ($listener in $listeners) {
            $owner = Get-CimInstance Win32_Process -Filter "ProcessId = $($listener.OwningProcess)" -ErrorAction SilentlyContinue
            if ($owner -and $owner.CommandLine -and
                $owner.CommandLine.IndexOf($resetWorkspaceMarker, [StringComparison]::OrdinalIgnoreCase) -ge 0) {
                Write-Host "Stopping the previous reset test server (PID $($owner.ProcessId), port $port)..."
                Stop-Process -Id $owner.ProcessId -Force -ErrorAction SilentlyContinue
            } else {
                throw "Port $port is in use by another program. Stop the running backend before resetting."
            }
        }
    }
    foreach ($port in @(8080, 8081, 8082)) {
        for ($i = 0; $i -lt 20 -and (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue); $i++) {
            Start-Sleep -Milliseconds 500
        }
        if (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue) {
            throw "Port $port is still in use. Stop the running backend before resetting."
        }
    }

    $resetToolDirectory = Join-Path $resetServerDirectory '.dart_tool'
    $null = New-Item -ItemType Directory -Path $resetToolDirectory -Force
    $resetLock = [IO.File]::Open(
        (Join-Path $resetToolDirectory 'reset-test.lock'),
        [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None
    )

    # Never recursively remove a path outside this exact disposable directory.
    $expectedRoot = [IO.Path]::GetFullPath((Join-Path $resetToolDirectory 'reset-test'))
    if ($resetRoot -ne $expectedRoot -or
        -not $resetRoot.StartsWith([IO.Path]::GetFullPath($resetServerDirectory) + [IO.Path]::DirectorySeparatorChar)) {
        throw 'Invalid reset workspace path.'
    }
    foreach ($path in @($resetToolDirectory, $resetRoot)) {
        if ((Test-Path -LiteralPath $path) -and
            ((Get-Item -LiteralPath $path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Refusing to reset a linked directory: $path"
        }
    }
    if (Test-Path -LiteralPath $resetRoot) {
        $links = Get-ChildItem -LiteralPath $resetRoot -Force -Recurse |
            Where-Object { $_.Attributes -band [IO.FileAttributes]::ReparsePoint }
        if ($links) { throw 'Refusing to remove links inside the reset workspace.' }
        Remove-Item -LiteralPath $resetRoot -Recurse -Force
    }

    $resetServer = Join-Path $resetRoot 'smart_course_registration_chatbot_server'
    $resetClient = Join-Path $resetRoot 'smart_course_registration_chatbot_client'
    $resetPackagesDirectory = Join-Path $resetRoot '.dart_tool'
    foreach ($path in @($resetServer, $resetClient, $resetPackagesDirectory)) {
        $null = New-Item -ItemType Directory -Path $path -Force
    }
    # Generate against a snapshot, so a fresh baseline never replaces Git history.
    foreach ($item in @('bin', 'lib', 'config', 'data', 'pubspec.yaml')) {
        Copy-Item -LiteralPath (Join-Path $resetServerDirectory $item) -Destination $resetServer -Recurse
    }
    $null = New-Item -ItemType Directory -Path (Join-Path $resetServer 'web')
    foreach ($item in @('static', 'pages', 'templates')) {
        Copy-Item -LiteralPath (Join-Path $resetServerDirectory "web/$item") -Destination (Join-Path $resetServer 'web') -Recurse
    }
    foreach ($item in @('lib', 'pubspec.yaml')) {
        Copy-Item -LiteralPath (Join-Path $resetRepoDirectory "smart_course_registration_chatbot_client/$item") -Destination $resetClient -Recurse
    }
    $workspaceYaml = Get-Content -LiteralPath (Join-Path $resetRepoDirectory 'pubspec.yaml') -Raw
    $workspaceYaml = $workspaceYaml -replace '(?m)^\s*- smart_course_registration_chatbot_flutter\s*\r?\n?', ''
    Write-ResetText -Path (Join-Path $resetRoot 'pubspec.yaml') -Content $workspaceYaml

    # Reuse resolved dependencies, relocating only the two copied packages.
    $packages = Get-Content -LiteralPath $resetPackageFile -Raw | ConvertFrom-Json
    $packageBaseUri = [Uri]::new([IO.Path]::GetFullPath($resetPackageFile))
    foreach ($package in $packages.packages) {
        $package.rootUri = [Uri]::new($packageBaseUri, [string]$package.rootUri).AbsoluteUri
        switch ($package.name) {
            '_' { $package.rootUri = [Uri]::new($resetRoot + '/').AbsoluteUri }
            'smart_course_registration_chatbot_server' { $package.rootUri = [Uri]::new($resetServer + '/').AbsoluteUri }
            'smart_course_registration_chatbot_client' { $package.rootUri = [Uri]::new($resetClient + '/').AbsoluteUri }
        }
    }
    $resetPackageConfig = Join-Path $resetPackagesDirectory 'package_config.json'
    Write-ResetText -Path $resetPackageConfig -Content ($packages | ConvertTo-Json -Depth 20)

    # Override process variables as well as the local YAML; never inherit a
    # development connection, repair flag or maintenance role from the terminal.
    $env:SERVERPOD_DATABASE_HOST = '127.0.0.1'
    $env:SERVERPOD_DATABASE_PORT = "$resetPort"
    $env:SERVERPOD_DATABASE_NAME = $resetDatabase
    $env:SERVERPOD_DATABASE_USER = 'postgres'
    $env:SERVERPOD_DATABASE_PASSWORD = $env:POSTGRES_PASSWORD
    $env:SERVERPOD_PASSWORD_database = $env:POSTGRES_PASSWORD
    $env:SERVERPOD_DATABASE_REQUIRE_SSL = 'false'
    $env:SERVERPOD_DATABASE_IS_UNIX_SOCKET = 'false'
    $env:SERVERPOD_DATABASE_SEARCH_PATHS = 'public'
    $env:SERVERPOD_REDIS_ENABLED = 'false'
    $env:SERVERPOD_APPLY_MIGRATIONS = 'true'
    $env:SERVERPOD_APPLY_REPAIR_MIGRATION = 'false'
    $env:SERVERPOD_API_SERVER_PORT = '8080'
    $env:SERVERPOD_INSIGHTS_SERVER_PORT = '8081'
    $env:SERVERPOD_WEB_SERVER_PORT = '8082'
    $env:SEED_DATA = 'false'

    $developmentConfig = Get-Content -LiteralPath (Join-Path $resetServer 'config/development.yaml') -Raw
    $developmentConfig = $developmentConfig -replace '(?ms)^database:\r?\n.*?(?=^\S|\z)', @"
database:
  host: 127.0.0.1
  port: $resetPort
  name: $resetDatabase
  user: postgres
  requireSsl: false

"@
    Write-ResetText -Path (Join-Path $resetServer 'config/development.yaml') -Content $developmentConfig

    Push-Location $resetServer
    $resetLocationPushed = $true
    Write-Host 'Generating code and one fresh migration in the reset workspace...'
    Invoke-ResetCommand -Command 'serverpod' -Arguments @('generate')
    Invoke-ResetCommand -Command 'serverpod' -Arguments @('create-migration', '--tag', 'reset-test')
    $versions = @(Get-ChildItem -LiteralPath (Join-Path $resetServer 'migrations') -Directory)
    if ($versions.Count -ne 1) { throw 'Expected exactly one fresh migration.' }

    Write-Host "Reset target: $resetDatabase on localhost:$resetPort (scrc-reset-test/postgres_reset)."
    Invoke-ResetCommand -Command 'docker' -Arguments (@('compose') + $resetComposeArgs + @('up', '-d', '--wait', 'postgres_reset'))
    # Fixed database name and a dedicated Compose service: no user-supplied SQL.
    $resetSql = @'
DROP DATABASE IF EXISTS smart_course_registration_chatbot_reset_test WITH (FORCE);
CREATE DATABASE smart_course_registration_chatbot_reset_test OWNER postgres;
'@
    $resetSql | & docker compose @resetComposeArgs exec -T postgres_reset psql -U postgres -d postgres -v ON_ERROR_STOP=1
    if ($LASTEXITCODE -ne 0) { throw 'Failed to recreate the disposable test database.' }

    Invoke-ResetCommand -Command 'dart' -Arguments @("--packages=$resetPackageConfig", 'bin/main.dart', '--mode', 'development', '--role', 'maintenance', '--apply-migrations')
    $env:SEED_DATA = 'true'
    Write-Host "Fresh migration: $($versions[0].Name)"
    Write-Host 'Starting server and seeding fresh test data. Stop with Ctrl+C.'
    Write-Host 'API: http://localhost:8080 | Health: http://localhost:8082/health'
    Invoke-ResetCommand -Command 'dart' -Arguments @("--packages=$resetPackageConfig", 'bin/main.dart', '--mode', 'development', '--role', 'monolith')
} finally {
    if ($resetLocationPushed) { Pop-Location }
    if ($resetLock) { $resetLock.Dispose() }
    # Environment variables are process-wide even when the script is not dot-sourced.
    foreach ($item in @(Get-ChildItem Env:)) {
        if (-not $resetEnvironment.ContainsKey($item.Name)) {
            [Environment]::SetEnvironmentVariable($item.Name, $null, 'Process')
        }
    }
    foreach ($name in $resetEnvironment.Keys) {
        [Environment]::SetEnvironmentVariable($name, $resetEnvironment[$name], 'Process')
    }
}
