param([Parameter(Mandatory=$true)][string]$Before, [Parameter(Mandatory=$true)][string]$After)
$ErrorActionPreference = 'Stop'
function Summarize($Path) {
    $rows = @(Get-Content -LiteralPath $Path | ForEach-Object {
        if ($_ -match 'frame times: (\d+) frames, median ([\d.]+) ms, p95 ([\d.]+), p99 ([\d.]+), longest ([\d.]+); (\d+) over 50 ms, (\d+) over 100 ms') {
            [pscustomobject]@{ Frames=[int]$Matches[1]; Median=[double]$Matches[2]; P95=[double]$Matches[3]; P99=[double]$Matches[4]; Longest=[double]$Matches[5]; Over50=[int]$Matches[6]; Over100=[int]$Matches[7] }
        }
    })
    if ($rows.Count -eq 0) { throw "No frame time windows in $Path" }
    [pscustomobject]@{
        Log=$Path; Windows=$rows.Count; Frames=($rows | Measure-Object Frames -Sum).Sum
        MeanWindowP95ms=[math]::Round(($rows | Measure-Object P95 -Average).Average,2)
        MeanWindowP99ms=[math]::Round(($rows | Measure-Object P99 -Average).Average,2)
        WorstFrameMs=($rows | Measure-Object Longest -Maximum).Maximum
        FramesOver50ms=($rows | Measure-Object Over50 -Sum).Sum
        FramesOver100ms=($rows | Measure-Object Over100 -Sum).Sum
        WindowsP95Within25ms=@($rows | Where-Object {$_.P95 -le 25}).Count
        WindowsP95Within16_7ms=@($rows | Where-Object {$_.P95 -le 16.7}).Count
    }
}
Summarize $Before | Format-List
Summarize $After | Format-List
