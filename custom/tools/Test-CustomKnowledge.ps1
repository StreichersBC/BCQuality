<#
.SYNOPSIS
    Validates BCQuality knowledge articles and their sample files without Python.

.DESCRIPTION
    PowerShell port of the knowledge-article rules in .github/scripts/validate_frontmatter.py
    (R01 to R14, R27, R28). Streichers maintains this script so custom rules can be checked on
    machines without Python. It does not cover action skills, meta skills, or host skills; run
    the upstream Python validator for those if Python becomes available.

    Frontmatter is parsed with a small reader that supports the forms BCQuality articles use:
    "key: value", "key: [a, b]", and block lists ("key:" followed by "- item" lines).

.PARAMETER Root
    BCQuality repository root. Defaults to the parent of this script's "custom" folder.

.PARAMETER Layer
    Layers to check. Default: custom. Use -Layer microsoft,community,custom to check all.

.EXAMPLE
    pwsh -NoProfile -File .\custom\tools\Test-CustomKnowledge.ps1

.EXAMPLE
    pwsh -NoProfile -File .\custom\tools\Test-CustomKnowledge.ps1 -Layer microsoft,community,custom
#>
[CmdletBinding()]
param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path,
    [string[]]$Layer = @('custom')
)

$ErrorActionPreference = 'Stop'
# -File passes "a,b,c" as one string, so split on commas here.
$Layer = @($Layer | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
foreach ($l in $Layer) {
    if ('microsoft', 'community', 'custom' -notcontains $l) { throw "Unknown layer '$l'. Use microsoft, community, or custom." }
}
$required = 'bc-version', 'domain', 'keywords', 'technologies', 'countries', 'application-area'
$kebab = '^[a-z0-9]+(-[a-z0-9]+)*$'
$maxLines = 100
$errors = [System.Collections.Generic.List[string]]::new()
$warnings = [System.Collections.Generic.List[string]]::new()

function Add-Finding([string]$Kind, [string]$Path, [string]$Rule, [string]$Message) {
    $rel = [System.IO.Path]::GetRelativePath($Root, $Path).Replace('\', '/')
    $line = "${rel}: $Rule $Message"
    if ($Kind -eq 'error') { $errors.Add($line) } else { $warnings.Add($line) }
}

function ConvertFrom-Scalar([string]$Text) {
    $t = $Text.Trim()
    if ($t.Length -ge 2 -and (($t[0] -eq '"' -and $t[-1] -eq '"') -or ($t[0] -eq "'" -and $t[-1] -eq "'"))) {
        return [pscustomobject]@{ Value = $t.Substring(1, $t.Length - 2); Quoted = $true }
    }
    return [pscustomobject]@{ Value = $t; Quoted = $false }
}

function Read-Frontmatter([string[]]$Lines) {
    # Returns @{ Map = ordered map; End = index of closing ---; Error = message or $null }
    if ($Lines.Count -eq 0 -or $Lines[0].TrimEnd() -ne '---') {
        return @{ Error = "missing opening '---' frontmatter delimiter" }
    }
    $end = -1
    for ($i = 1; $i -lt $Lines.Count; $i++) { if ($Lines[$i].TrimEnd() -eq '---') { $end = $i; break } }
    if ($end -lt 0) { return @{ Error = "missing closing '---' frontmatter delimiter" } }

    $map = [ordered]@{}
    $current = $null
    for ($i = 1; $i -lt $end; $i++) {
        $l = $Lines[$i]
        if ($l -match '^\s*(#.*)?$') { continue }
        if ($l -match '^\s+-\s*(.*)$' -and $current) {
            if ($map[$current] -isnot [System.Collections.IList]) { $map[$current] = [System.Collections.Generic.List[object]]::new() }
            $map[$current].Add((ConvertFrom-Scalar $Matches[1]))
            continue
        }
        if ($l -match '^([A-Za-z0-9_-]+):\s*(.*?)\s*(#.*)?$') {
            $key = $Matches[1]; $raw = $Matches[2]; $current = $key
            if ($map.Contains($key)) { return @{ Error = "duplicate frontmatter key '$key'" } }
            if ($raw -eq '') { $map[$key] = $null; continue }
            if ($raw -match '^\[(.*)\]$') {
                $items = [System.Collections.Generic.List[object]]::new()
                foreach ($part in ($Matches[1] -split ',')) { if ($part.Trim() -ne '') { $items.Add((ConvertFrom-Scalar $part)) } }
                $map[$key] = $items
            } else {
                $map[$key] = ConvertFrom-Scalar $raw
            }
            continue
        }
        return @{ Error = "YAML parse error on line $($i + 1): '$l'" }
    }
    return @{ Map = $map; End = $end; Error = $null }
}

function Get-ListValues($Value) {
    if ($Value -is [System.Collections.IList]) { return @($Value | ForEach-Object { $_.Value }) }
    return $null
}

function Test-BcVersion($Value) {
    if ($Value -isnot [System.Collections.IList] -or $Value.Count -eq 0) { return 'must be a non-empty list' }
    $vals = @($Value | ForEach-Object { $_ })
    if ($vals.Count -eq 1 -and $vals[0].Value -eq 'all' ) { return $null }
    if ($vals.Value -contains 'all') { return "'all' is mutually exclusive with explicit versions" }
    $allInts = $true
    foreach ($v in $vals) { if ($v.Quoted -or $v.Value -notmatch '^-?\d+$') { $allInts = $false } }
    if ($allInts) {
        if ($vals | Where-Object { [int]$_.Value -le 0 }) { return 'integers must be positive' }
        return $null
    }
    if ($vals.Count -eq 1 -and $vals[0].Value -match '^(\d+)\.\.(\d+)?$') {
        if ($Matches[2] -and [int]$Matches[1] -gt [int]$Matches[2]) { return "range '$($vals[0].Value)' is not ascending" }
        return $null
    }
    return 'must be [all], a list of integers, or a range shorthand like [26..28] or [26..]'
}

$checked = 0
foreach ($layerName in $Layer) {
    $knowledgeRoot = Join-Path $Root "$layerName/knowledge"
    if (-not (Test-Path $knowledgeRoot)) { continue }

    # Articles
    foreach ($file in Get-ChildItem $knowledgeRoot -Recurse -File -Filter *.md) {
        $checked++
        $rel = [System.IO.Path]::GetRelativePath($Root, $file.FullName).Replace('\', '/')
        $parts = $rel.Split('/')
        if ($parts.Count -ne 4) { Add-Finding error $file.FullName 'R13' "knowledge file must live at <layer>/knowledge/<domain>/<slug>.md; got $rel"; continue }
        if ($file.BaseName -cnotmatch $kebab) { Add-Finding error $file.FullName 'R12' "filename slug must be lowercase kebab-case: '$($file.BaseName)'" }

        $lines = [System.IO.File]::ReadAllLines($file.FullName)
        $fm = Read-Frontmatter $lines
        if ($fm.Error) { Add-Finding error $file.FullName 'R01' $fm.Error; continue }
        $map = $fm.Map

        $missing = $required | Where-Object { -not $map.Contains($_) }
        $extra = $map.Keys | Where-Object { $required -notcontains $_ }
        if ($missing) { Add-Finding error $file.FullName 'R02' "missing required frontmatter keys: $($missing -join ', ')" }
        if ($extra) { Add-Finding error $file.FullName 'R02' "unexpected frontmatter keys: $($extra -join ', ')" }
        foreach ($k in $required) {
            if ($map.Contains($k) -and ($null -eq $map[$k] -or ($map[$k] -is [System.Collections.IList] -and $map[$k].Count -eq 0) -or ($map[$k] -isnot [System.Collections.IList] -and $map[$k].Value -eq ''))) {
                Add-Finding error $file.FullName 'R02' "frontmatter key '$k' must not be empty"
            }
        }

        if ($map.Contains('bc-version') -and $null -ne $map['bc-version']) {
            $msg = Test-BcVersion $map['bc-version']; if ($msg) { Add-Finding error $file.FullName 'R03' "bc-version: $msg" }
        }
        if ($map.Contains('domain') -and $null -ne $map['domain']) {
            if ($map['domain'] -is [System.Collections.IList] -or $map['domain'].Value.Trim() -eq '') { Add-Finding error $file.FullName 'R04' 'domain must be a non-empty string' }
            elseif ($map['domain'].Value -cne $parts[2]) { Add-Finding error $file.FullName 'R27' "frontmatter domain '$($map['domain'].Value)' must match directory '$($parts[2])'" }
        }
        $kw = Get-ListValues $map['keywords']
        if ($map.Contains('keywords')) {
            if (-not $kw) { Add-Finding error $file.FullName 'R05' 'keywords must be a non-empty list of strings' }
            else { $bad = $kw | Where-Object { $_ -cnotmatch $kebab }; if ($bad) { Add-Finding error $file.FullName 'R05' "keywords must be lowercase kebab-case: $($bad -join ', ')" } }
        }
        $tech = Get-ListValues $map['technologies']
        if ($map.Contains('technologies')) {
            if (-not $tech) { Add-Finding error $file.FullName 'R06' 'technologies must be a non-empty list of strings' }
            elseif ($tech -contains 'all') { Add-Finding error $file.FullName 'R06' "technologies must not use the 'all' sentinel; list each technology explicitly" }
        }
        $ctry = Get-ListValues $map['countries']
        if ($map.Contains('countries')) {
            if (-not $ctry) { Add-Finding error $file.FullName 'R07' 'countries must be a non-empty list of strings' }
            elseif ($ctry -contains 'w1' -and $ctry.Count -gt 1) { Add-Finding error $file.FullName 'R07' "'w1' is mutually exclusive with country codes" }
            elseif ($ctry -notcontains 'w1') { $bad = $ctry | Where-Object { $_ -cnotmatch '^[a-z]{2}$' }; if ($bad) { Add-Finding error $file.FullName 'R07' "countries must be lowercase ISO alpha-2 codes or [w1]: $($bad -join ', ')" } }
        }
        $area = Get-ListValues $map['application-area']
        if ($map.Contains('application-area')) {
            if (-not $area) { Add-Finding error $file.FullName 'R08' 'application-area must be a non-empty list of strings' }
            elseif ($area -contains 'all' -and $area.Count -gt 1) { Add-Finding error $file.FullName 'R08' "'all' is mutually exclusive with specific application areas" }
        }

        $body = ($lines | Select-Object -Skip ($fm.End + 1)) -join "`n"
        if ($body -notmatch '(?m)^##\s+Description\s*$') { Add-Finding error $file.FullName 'R09' "missing required '## Description' section" }
        if ($body -match '(?m)^```') { Add-Finding error $file.FullName 'R10' 'knowledge files must not contain fenced code blocks' }
        if ($lines.Count -gt $maxLines) { Add-Finding error $file.FullName 'R11' "file is $($lines.Count) lines; max is $maxLines" }

        foreach ($m in [regex]::Matches(($lines -join "`n"), '`([a-z0-9]+(?:-[a-z0-9]+)*\.(?:good|bad)\.[a-z0-9]+)`')) {
            if (-not (Test-Path (Join-Path $file.DirectoryName $m.Groups[1].Value) -PathType Leaf)) {
                Add-Finding error $file.FullName 'R28' "referenced sample does not exist: '$($m.Groups[1].Value)'"
            }
        }
    }

    # Samples
    foreach ($domainDir in Get-ChildItem $knowledgeRoot -Directory) {
        $articles = @{}
        foreach ($a in Get-ChildItem $domainDir.FullName -File -Filter *.md) { $articles[$a.BaseName] = [System.IO.File]::ReadAllText($a.FullName) }
        foreach ($entry in Get-ChildItem $domainDir.FullName -File | Where-Object { $_.Extension -ne '.md' }) {
            if ($entry.Name -notmatch '^(?<slug>[a-z0-9]+(?:-[a-z0-9]+)*)\.(?<kind>[a-z0-9]+)\.(?<ext>[a-z0-9]+)$') {
                Add-Finding error $entry.FullName 'R14' "sample file name must match '<slug>.<kind>.<ext>' with kebab-case slug: '$($entry.Name)'"; continue
            }
            $slug = $Matches.slug; $kind = $Matches.kind
            if (-not $articles.ContainsKey($slug)) { Add-Finding error $entry.FullName 'R14' "orphan sample: no matching article '$slug.md'" }
            elseif (-not $articles[$slug].Contains($entry.Name)) { Add-Finding error $entry.FullName 'R28' "sample is not referenced by its article '$slug.md'" }
            if ('good', 'bad' -notcontains $kind) { Add-Finding warning $entry.FullName 'R14' "non-standard sample kind '$kind'; standard kinds are bad, good" }
        }
    }
}

$warnings | ForEach-Object { Write-Host "WARNING $_" -ForegroundColor Yellow }
$errors | ForEach-Object { Write-Host "ERROR   $_" -ForegroundColor Red }
Write-Host ("Knowledge validation ({0}): {1} article(s), {2} error(s), {3} warning(s)." -f ($Layer -join ', '), $checked, $errors.Count, $warnings.Count)
if ($errors.Count -gt 0) { exit 1 }
