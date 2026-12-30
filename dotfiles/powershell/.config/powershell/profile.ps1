# OldWorld colors. These are the terminal's own colors, so they follow dark and light mode,
# also while PowerShell is open. The exception is dim text: #6c6874 is readable in both modes,
# while the terminal's dark gray, which PowerShell uses by default, is nearly invisible.
# The console has only 16 colors, and dark gray is readable there
$dim = if ($env:TERM -eq 'linux') { "`e[90m" } else { "`e[38;2;108;104;116m" }

# Output
$PSStyle.Formatting.TableHeader = "`e[34;1m"
$PSStyle.Formatting.CustomTableHeaderLabel = "`e[34;1;3m"
$PSStyle.Formatting.FormatAccent = "`e[34;1m"
$PSStyle.Formatting.Error = "`e[31m"
$PSStyle.Formatting.ErrorAccent = "`e[36m"
$PSStyle.Formatting.Warning = "`e[33m"
$PSStyle.Formatting.Verbose = $dim
$PSStyle.Formatting.Debug = $dim
$PSStyle.Formatting.FeedbackName = "`e[33m"
$PSStyle.Formatting.FeedbackText = "`e[36m"
$PSStyle.Formatting.FeedbackAction = "`e[37m"
$PSStyle.Progress.Style = "`e[33m"

# File names, the same as in ls
$PSStyle.FileInfo.Directory = "`e[34;1m"
$PSStyle.FileInfo.SymbolicLink = "`e[36;1m"
$PSStyle.FileInfo.Executable = "`e[32;1m"
foreach ($extension in '.zip', '.tgz', '.gz', '.tar', '.nupkg', '.cab', '.7z') {
    $PSStyle.FileInfo.Extension[$extension] = "`e[31;1m"
}
foreach ($extension in '.ps1', '.psd1', '.psm1', '.ps1xml') {
    $PSStyle.FileInfo.Extension[$extension] = "`e[33m"
}

# The command line. Scripts run without PSReadLine
if (Get-Module PSReadLine) {
    Set-PSReadLineOption -Colors @{
        ContinuationPrompt     = $dim
        Default                = "`e[37m"
        Command                = "`e[32m"
        Comment                = $dim
        Keyword                = "`e[35m"
        String                 = "`e[33m"
        Operator               = "`e[37m"
        Variable               = "`e[36m"
        Parameter              = "`e[34m"
        Type                   = "`e[33m"
        Number                 = "`e[35m"
        Member                 = "`e[37m"
        Emphasis               = "`e[36;1m"
        Error                  = "`e[31m"
        Selection              = "`e[30;43m"
        InlinePrediction       = $dim
        ListPrediction         = "`e[33m"
        ListPredictionSelected = "`e[40m"
        ListPredictionTooltip  = $dim
    }
}

Remove-Variable dim, extension -ErrorAction Ignore
