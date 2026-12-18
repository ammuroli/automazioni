#Requires -Version 7
# Backup verificato delle risposte di un modulo Netlify Forms (sola lettura).
# L'archivio contiene dati personali in chiaro: non pubblicarlo.
param(
    [Parameter(Mandatory)][string]$SiteId,
    [Parameter(Mandatory)][string]$FormId,
    [string]$Destinazione = (Join-Path $PSScriptRoot 'backup')
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$pageSize = 100

function Invoke-NetlifyRead {
    param([string]$Method, [hashtable]$Data)
    $output = & netlify api $Method --data ($Data | ConvertTo-Json -Compress) 2>$null
    if ($LASTEXITCODE -ne 0) { throw "Lettura fallita ($Method): verificare accesso e rete." }
    return (($output -join "`n") | ConvertFrom-Json)
}

function Get-FormCount {
    $form = @(Invoke-NetlifyRead 'listSiteForms' @{ site_id = $SiteId } | Where-Object { $_.id -eq $FormId })
    if ($form.Count -ne 1) { throw 'Modulo non trovato nel sito indicato.' }
    return [int]$form[0].submission_count
}

function Add-ZipText {
    param($Archive, [string]$Name, [string]$Value)
    $writer = [System.IO.StreamWriter]::new($Archive.CreateEntry($Name).Open(), [System.Text.UTF8Encoding]::new($false))
    try { $writer.Write($Value) } finally { $writer.Dispose() }
}

if (-not (Get-Command netlify -ErrorAction SilentlyContinue)) { throw 'Netlify CLI non disponibile.' }

# 1. Scarica tutte le pagine. Se il conteggio cambia durante la lettura, riprova una volta.
$rows = $null
for ($attempt = 1; $attempt -le 2 -and $null -eq $rows; $attempt++) {
    $before = Get-FormCount
    $collected = [System.Collections.Generic.List[object]]::new()
    $ids = [System.Collections.Generic.HashSet[string]]::new()
    $page = 1
    do {
        $batch = @(Invoke-NetlifyRead 'listFormSubmissions' @{ form_id = $FormId; page = $page; per_page = $pageSize })
        foreach ($item in $batch) {
            if (-not $item.id -or -not $ids.Add([string]$item.id)) { throw 'Risposta senza ID o duplicata tra le pagine.' }
            $collected.Add($item)
        }
        $page++
    } while ($batch.Count -eq $pageSize)
    $after = Get-FormCount
    if ($collected.Count -eq $after -and $before -eq $after) { $rows = $collected.ToArray() }
}
if ($null -eq $rows) { throw 'Conteggio variato o incompleto: nessun backup creato.' }

# 2. Crea l'archivio con un nome provvisorio.
$stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
$folder = (New-Item -ItemType Directory -Path (Join-Path $Destinazione $stamp)).FullName
$temp = Join-Path $folder 'in-corso.tmp'
$name = "risposte-$stamp.zip"

try {
    $zip = [System.IO.Compression.ZipFile]::Open($temp, 'Create')
    try { Add-ZipText $zip 'risposte.json' (ConvertTo-Json -InputObject $rows -Depth 100) } finally { $zip.Dispose() }

    # 3. Rilegge l'archivio e controlla che contenga tutte le risposte.
    $zip = [System.IO.Compression.ZipFile]::OpenRead($temp)
    try {
        $reader = [System.IO.StreamReader]::new($zip.GetEntry('risposte.json').Open())
        try { $saved = @($reader.ReadToEnd() | ConvertFrom-Json) } finally { $reader.Dispose() }
    } finally { $zip.Dispose() }
    if ($saved.Count -ne $rows.Count) { throw 'Verifica dell''archivio fallita.' }

    # 4. Solo ora assegna il nome definitivo e salva l'impronta.
    $file = Join-Path $folder $name
    Move-Item -LiteralPath $temp -Destination $file
    $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
    "$hash  $name" | Set-Content -LiteralPath (Join-Path $folder 'SHA256SUMS.txt')
    Write-Output "Backup completato: $($rows.Count) risposte, SHA-256 $hash"
} catch {
    Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue
    throw
}
