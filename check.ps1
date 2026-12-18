# Run from the repository root. Check new pages and links added to existing pages.
$ErrorActionPreference = 'Stop'
git diff --check HEAD -- wiki
if ($LASTEXITCODE) { throw 'Whitespace check failed' }

$targets = @{}
foreach ($page in Get-ChildItem wiki -Recurse -Filter *.md) {
    $targets[$page.BaseName] = $true
    $body = [IO.File]::ReadAllText($page.FullName)
    if ($body -match '(?m)^title: *(.+)$') {
        $targets[$Matches[1].Trim().Trim('"')] = $true
    }
}

function Test-WikiLinks([string]$body) {
    foreach ($link in [regex]::Matches($body, '\[\[([^|#\]]+)')) {
        # Markdown tables escape the alias separator as \|.
        $name = $link.Groups[1].Value.TrimEnd('\')
        if (!$targets.ContainsKey($name)) { throw "Missing wiki target: $name" }
    }
}

$changes = git diff -U0 HEAD -- 'wiki/*.md'
if ($LASTEXITCODE) { throw 'Cannot read wiki diff' }
foreach ($line in $changes) {
    if ($line.StartsWith('+')) { Test-WikiLinks $line }
}
$newPages = @(git ls-files --others --exclude-standard -- 'wiki/*.md')
if ($LASTEXITCODE) { throw 'Cannot list new pages' }
foreach ($path in $newPages) {
    $body = Get-Content -LiteralPath $path -Raw -Encoding utf8
    if ($body -notmatch '(?s)^---\r?\n(.+?)\r?\n---') { throw "Missing frontmatter in $path" }
    $header = $Matches[1]
    foreach ($key in 'title','type','tags','created','sources') {
        if ($header -notmatch "(?m)^${key}: +\S") { throw "Missing $key in $path" }
    }
    Test-WikiLinks $body
}
Write-Output "PASS: wiki changes ($($newPages.Count) new pages)"
