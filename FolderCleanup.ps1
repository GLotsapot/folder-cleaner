<#
.SYNOPSIS
Delete files in a folder over a certain amount of days old, and delete empty folders

.DESCRIPTION
Recursively deletes files in the specified folder whose last write time is older than the specified
number of days, then deletes any folders left empty by that cleanup.
File removal is defined by the files last write time, not creation time.
Files that cannot be deleted are reported and logged, and the script continues with the remaining files.
Progress is written to a FolderCleanup_<timestamp>.log file created inside the folder being cleaned,
so the log is removed on a later run once it is older than the retention age.
Use -WhatIf to preview the cleanup without deleting anything. A dry run reports to the console only:
no log file is created and the folder contents are left untouched.

.PARAMETER path
Specifies the folder to cleanup

.PARAMETER age
Specifies how many days of files to keep

.EXAMPLE
Delete everything in the Temp folder that's over 30 days old
FolderCleanup -path "c:\temp" -age 30

.EXAMPLE
Preview what would be deleted in the Temp folder without deleting anything or writing a log file
FolderCleanup -path "c:\temp" -age 30 -WhatIf

.NOTES
AUTHORS
Sawyer Peacock - OGELP SysAdmin

VERSION HISTORY
See CHANGELOG.md for the version history of this script.

#>

[CmdletBinding(SupportsShouldProcess=$True)]
 param (
    [Parameter(Mandatory=$True)]
    [string]$path,
    [int]$age = 30
 )

if($age -lt 0) { $age = $age * -1 }

# $LogName = $(Get-Item -Path $path).FullName + "\FolderCleanup_" + $(Get-Date -Format "yyyyMMdd_hhmmss") + ".log"
$LogName = "FolderCleanup_" + $(Get-Date -Format "yyyyMMdd_hhmmss") + ".log"

# Reports progress to the console and, unless running under -WhatIf, to the log file as well
function Write-CleanupLog {
    param([string]$Message)

    if($WhatIfPreference) {
        # A dry run must never create or modify the log file
        Write-Output $Message
    }
    else {
        Write-Output $Message | Tee-Object -Append -FilePath $LogName
    }
}

 if(Test-Path -Path $path) {
    # Switch to the folder so the log sticks with the folder being cleaned.
    # Push/Pop-Location hands the caller's working directory back, even if the cleanup throws.
    Push-Location -Path $path
    try {
        Write-CleanupLog "Cleaning $path of files older than $age days"
        Write-CleanupLog "Deleting old files....."

        $files = Get-ChildItem -recurse -File -Path $path | 
            Where-Object {!$_.PSIsContainer -and $_.LastWriteTime.AddDays($age) -lt (get-date)}
        foreach ($file in $files)
        {
            if($PSCmdlet.ShouldProcess($file.FullName, "Delete file"))
            {
                Write-CleanupLog "-- Deleting $file"
                $file | Remove-Item -Confirm:$false -ErrorAction SilentlyContinue -ErrorVariable err
                if($err)
                {
                    Write-CleanupLog "---- Failed to delete! $err"
                }
            }
        }

        Write-CleanupLog "Deleting Empty Folders...."

        $folders = Get-ChildItem -recurse -Directory -Path $path | 
            Where-Object {$_.PSIsContainer -and @(Get-ChildItem -Lit $_.Fullname -r | Where-Object {!$_.PSIsContainer}).Length -eq 0} 
        foreach ($folder in $folders)
        {
            if($PSCmdlet.ShouldProcess($folder.FullName, "Delete empty folder"))
            {
                Write-CleanupLog "-- Deleting $folder"
                Remove-Item $folder -Recurse -Confirm:$false
            }
        }
    }
    finally {
        Pop-Location
    }
 }
 else {
    throw "The folder does not exist: $path"
 }
