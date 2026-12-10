# Changelog

All notable changes to `FolderCleanup.ps1` are documented in this file.
The format follows the [GitLab changelog](https://docs.gitlab.com/user/project/changelogs/) conventions, so GitLab can insert generated entries without reordering the file.

## 1.3.0-beta (2022-06-06)

### added

- `-WhatIf` and `-Confirm` support through `SupportsShouldProcess`. A `-WhatIf` dry run reports to the console only: nothing is deleted and no log file is created.
- `Write-CleanupLog` helper, so console and log file output are written from one place.

### changed

- Replaced aliases with full cmdlet and parameter names for easier code maintenance.
- Both `Remove-Item` calls now pass `-Confirm:$false`, so the script's own confirmation prompt is not followed by a second prompt from the cmdlet.
- Version history moved out of the script's `.NOTES` help block and into this file.

### fixed

- Corrected the `.DESCRIPTION` help block, which described an unrelated Access Database sync script.
- Corrected the `.PARAMETER age` help text ("Specifis how how many days of files to keep").
- Removed the unused `.\` default from the mandatory `$path` parameter.
- The script now restores the caller's working directory when it finishes, using `Push-Location` and `Pop-Location`.

## 1.2.0 (2019-04-14)

### added

- Logging to a file in the scanned folder, so the log cleans itself up with the rest of the folder.

### fixed

- Resolved the backwards `$age` variable.
- Added a check to ensure `$age` is a positive number (kept for backwards compatibility).

### changed

- Made `$path` a required parameter to prevent accidental Script Seppuku.

## 1.1.0 (2019-03-30)

### added

- Added a check that the target folder exists before cleaning it.
- Added additional console output.

## 1.0.0 (2019-03-22)

### added

- Initial commit of the script.
