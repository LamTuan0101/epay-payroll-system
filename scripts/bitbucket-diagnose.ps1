#requires -Version 7.0
[CmdletBinding()]
param([switch]$CreateProject, [switch]$CreateRepo, [string]$ProjectKey = 'EPAY')
$ErrorActionPreference = 'Stop'
$ws = 'epay-team-2026'
$repo = 'epay-payroll-system'
$base = 'https://api.bitbucket.org/2.0'
$projects = "/workspaces/$ws/projects"
$repos = "/repositories/$ws"
if ($ProjectKey -notmatch '^[A-Za-z0-9_-]+$') { throw 'Invalid project key' }
$email = (Read-Host 'Email Atlassian').Trim()
$cred = [pscredential]::new($email,(Read-Host 'Bitbucket API token' -AsSecureString))

function Request-Bitbucket($Path, $Payload = $null) {
    $params = @{
        Uri = "$base$Path"
        Authentication = 'Basic'
        Credential = $cred
        MaximumRedirection = 0
        SkipHttpErrorCheck = $true
        StatusCodeVariable = 'code'
        Method = 'GET'
    }
    if ($null -ne $Payload) {
        $params.Method = 'POST'
        $params.ContentType = 'application/json'
        $params.Body = ConvertTo-Json $Payload -Depth 5
    }
    $data = Invoke-RestMethod @params
    Write-Host "$($params.Method) $Path -> $code"
    if ($Path -eq "$repos/$repo" -and $params.Method -eq 'GET') { $script:repoCode = $code }
    if ($code -notin 200,201) {
        Write-Warning "$($data.error.message) $($data.error.fields.__all__) $($data.error.detail.required)"
        if ($params.Method -eq 'POST') { throw 'Create failed. Check permissions and duplicate names before retrying.' }
        return $null
    }
    return $data
}

function Read-Pages($Path) {
    $items = @()
    do {
        $page = Request-Bitbucket $Path
        if ($null -eq $page -or $null -eq $page.values) { return $null }
        $items += @($page.values)
        if (!$page.next) { break }
        if (!$page.next.StartsWith("$base/")) { throw 'Unexpected pagination URL' }
        $Path = $page.next.Substring($base.Length)
    } while ($true)
    return @{items=$items}
}

try {
    $w = Request-Bitbucket "/workspaces/$ws"
    $p = Request-Bitbucket "/user/workspaces/$ws/permission"
    Write-Host "Workspace $($w.slug) | permission $($p.permission)"
    $a = Read-Pages $projects
    $b = Read-Pages $repos
    if ($a) { Write-Host "Visible projects: $($a.items.Count)"; $a.items | Format-Table key,name }
    if ($b) { Write-Host "Visible repositories: $($b.items.Count)"; $b.items | Format-Table full_name,is_private }
    $target = Request-Bitbucket "$repos/$repo"
    if ($target) {
        $target | Select-Object full_name,is_private,@{n='URL';e={$_.links.html.href}}
        return
    }
    if (!$CreateProject -and !$CreateRepo) { Write-Warning 'Read-only check finished. A 404 does not prove absence.'; return }
    if ($script:repoCode -ne 404 -or $w.slug -ne $ws -or !$a -or !$b -or !$p) { throw 'Incomplete access checks' }
    if ($b.items.slug -contains $repo) { throw 'Repository listed but inaccessible' }
    $name = 'EPay Payroll Management'
    $matchesByName = @($a.items | Where-Object name -eq $name)
    if ($matchesByName.Count -eq 1) { $ProjectKey = $matchesByName[0].key }
    $project = $a.items | Where-Object key -eq $ProjectKey
    if (!$project -and $CreateProject) {
        $null = Request-Bitbucket $projects @{name=$name;key=$ProjectKey;is_private=$true}
        $project = Request-Bitbucket "$projects/$ProjectKey"
    }
    if (!$project -or $project.name -ne $name) { throw 'Project missing, inaccessible or name mismatch' }
    if ($CreateRepo) {
        $null = Request-Bitbucket "$repos/$repo" @{scm='git';is_private=$true;project=@{key=$project.key}}
        $check = Request-Bitbucket "$repos/$repo"
        if ($check.full_name -ne "$ws/$repo" -or !$check.is_private -or $check.project.key -ne $project.key) {
            throw 'Cannot verify private repository. Do not repeat POST.'
        }
        Write-Host "Verified: $($check.links.html.href)"
    }
} finally { Remove-Variable cred -ErrorAction SilentlyContinue }
