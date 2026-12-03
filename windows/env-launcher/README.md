# EnvLauncher

EnvLauncher starts a Windows program with environment variables loaded from a
file and/or supplied on the command line. The variables are applied to the
launched program and do not change the environment of the current shell.

The included registry file adds **Mendix Project (with env)** as an option for
opening `.mpr` files. It launches Mendix Version Selector through EnvLauncher.

## Requirements

- Windows PowerShell
- Windows

## Configure the `.mpr` file option

1. Copy `EnvLauncher.ps1` to the location expected by the registry command
   (by default, `C:\Program Files\Misc\EnvLauncher.ps1`).
2. Open `EnvLauncher-MendixStudioWithEnv.reg` in a text editor and update the
   command's launcher path and Mendix Version Selector path if your
   installations differ. The active command is stored as a hexadecimal
   expandable registry value; the commented line above it shows the readable
   equivalent.
3. Ensure `%USERPROFILE%\.config\EnvLauncher.env` exists. It can be empty if
   you do not need any overrides.
4. Import the `.reg` file (for example, by double-clicking it) and confirm the
   Registry Editor prompt. It adds a per-user Open With option for `.mpr`
   files; it does not set it as the default application.

The default command is equivalent to:

```text
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Program Files\Misc\EnvLauncher.ps1" --env-file "%USERPROFILE%\.config\EnvLauncher.env" -- "C:\Program Files\Mendix\Version Selector\VersionSelector.exe" "/file:%1"
```

Only import registry files you trust. This file changes registry settings for
the current Windows user.

## Environment file format

Use one `NAME=VALUE` assignment per line. Blank lines and lines whose first
non-whitespace character is `#` are ignored. Matching single or double quotes
surrounding a value are removed.

```dotenv
JAVA_HOME=C:\Tools\Java
MENDIX_LICENSE_PATH="C:\Users\Alice\mendix\license"
# Values may contain equals signs
TOKEN=abc=123
```

Names must begin with a letter or underscore and may then contain letters,
digits, or underscores. Do not use `export` prefixes. Values are trimmed at
their ends, so quote a value if its meaningful content needs surrounding
whitespace.

## Run EnvLauncher directly

Overrides can be provided with `--set-env NAME=VALUE`, loaded from a file with
`--env-file PATH`, or combined. Separate the launcher options from the target
program and its arguments with `--`:

```powershell
powershell.exe -NoProfile -File .\EnvLauncher.ps1 `
  --env-file .\local.env `
  --set-env APP_MODE=development `
  -- "C:\Path With Spaces\program.exe" "--input" "C:\data\file.txt"
```

The target executable is required. Launcher options must appear before `--`;
all remaining arguments are passed to the target. An environment file must
exist, and malformed assignments or unexpected launcher options produce an
error.
