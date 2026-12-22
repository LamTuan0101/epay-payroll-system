#requires -Version 7.0
[CmdletBinding()]
param([switch]$CreateProject)
& "$PSScriptRoot/bitbucket-diagnose.ps1" -CreateRepo -CreateProject:$CreateProject
