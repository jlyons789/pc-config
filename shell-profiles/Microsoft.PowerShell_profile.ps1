Import-Module -Name Terminal-Icons
Import-Module PSReadline
$PSReadLineOptions = @{
	CompletionQueryItems = 5
	EditMode = "Windows"
	HistoryNoDuplicates = $true
	PredictionSource = "History"
	PredictionViewStyle = "ListView"
}
Set-PSReadLineOption @PSReadLineOptions
oh-my-posh prompt init pwsh --config D:/dev/pc-config/omp-themes/mytheme_craver.omp.json | Invoke-Expression