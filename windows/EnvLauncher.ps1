
# EnvLauncher.ps1

function Set-EnvironmentAssignment([string]$assignment, [string]$source) {
    $separator = $assignment.IndexOf('=')

    if ($separator -le 0) {
        throw "Invalid environment assignment in ${source}: $assignment"
    }

    $name = $assignment.Substring(0, $separator).Trim()
    $value = $assignment.Substring($separator + 1).Trim()

    if ($name -notmatch '^[a-zA-Z_][a-zA-Z0-9_]*$') {
        throw "Invalid environment variable name in ${source}: $name"
    }

    # Remove matching surrounding quotes.
    if ($value.Length -ge 2) {
        if (($value.StartsWith('"') -and $value.EndsWith('"')) -or
            ($value.StartsWith("'") -and $value.EndsWith("'"))) {
            $value = $value.Substring(1, $value.Length - 2)
        }
    }

    Set-Item -Path "Env:$name" -Value $value
}

$allArgs = @($args)
$i = 0

# Parse environment overrides
while ($i -lt $allArgs.Count -and $allArgs[$i] -ne '--') {
    $option = $allArgs[$i]
    $i++

    switch ($option) {
        '--set-env' {
            if ($i -ge $allArgs.Count) {
                throw "Missing NAME=VALUE after --set-env"
            }

            Set-EnvironmentAssignment $allArgs[$i] '--set-env'
            $i++
        }

        '--env-file' {
            if ($i -ge $allArgs.Count) {
                throw "Missing file path after --env-file"
            }

            $envFile = $allArgs[$i]
            $i++

            if (-not (Test-Path -LiteralPath $envFile -PathType Leaf)) {
                throw "Environment file not found: $envFile"
            }

            $lineNumber = 0

            foreach ($line in Get-Content -LiteralPath $envFile -ErrorAction Stop) {
                $lineNumber++
                $line = $line.Trim()

                if (-not $line -or $line.StartsWith('#')) {
                    continue
                }

                Set-EnvironmentAssignment $line "${envFile}:$lineNumber"
            }
        }

        default {
            throw "Unexpected argument: $option"
        }
    }
}

if ($i -ge $allArgs.Count -or $allArgs[$i] -ne '--') {
    throw "Missing -- separator"
}

$i++

if ($i -ge $allArgs.Count) {
    throw "Missing target executable"
}

$target = $allArgs[$i]
$targetArgs = @($allArgs | Select-Object -Skip ($i + 1))

# Quote arguments according to Windows command-line conventions.
function Quote-Argument([string]$arg) {
    if ($arg.Length -gt 0 -and $arg -notmatch '[\s"]') {
        return $arg
    }

    $result = [System.Text.StringBuilder]::new()
    [void]$result.Append('"')
    $slashes = 0

    foreach ($c in $arg.ToCharArray()) {
        if ($c -eq '\') {
            $slashes++
        }
        elseif ($c -eq '"') {
            [void]$result.Append(('\' * (2 * $slashes + 1)))
            [void]$result.Append('"')
            $slashes = 0
        }
        else {
            [void]$result.Append(('\' * $slashes))
            [void]$result.Append($c)
            $slashes = 0
        }
    }

    [void]$result.Append(('\' * (2 * $slashes)))
    [void]$result.Append('"')

    return $result.ToString()
}

$startParams = @{
    FilePath = $target
}

if ($targetArgs.Count -gt 0) {
    $startParams.ArgumentList = (
        $targetArgs | ForEach-Object { Quote-Argument $_ }
    ) -join ' '
}

Start-Process @startParams
