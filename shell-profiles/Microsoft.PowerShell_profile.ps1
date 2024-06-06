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
oh-my-posh prompt init pwsh --config 'https://gist.githubusercontent.com/jlyons789/84706232f38edb6e71ac43da45f5f0d9/raw/f9f50ebdd0669154b6c2a8933db6162c5c33b50b/jl789_craver.omp.json' | Invoke-Expression