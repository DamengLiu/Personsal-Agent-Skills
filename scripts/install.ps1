param([ValidateSet('document-craft')][string]$Name='document-craft')
& "$PSScriptRoot/manage.ps1" -Name $Name -Mode install
