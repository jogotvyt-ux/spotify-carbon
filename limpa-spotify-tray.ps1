# Spotify Carbon - limpador com icone na bandeja do sistema
# Clique no icone perto do relogio: Ligado (X) / Desligado / Sair.
# A cada 10 segundos, quando LIGADO: libera a memoria de trabalho do Spotify
# e apaga SOMENTE o cache de navegacao dele (login e dados pessoais intactos).

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -Namespace Win32 -Name PsApi -MemberDefinition @'
[DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(IntPtr hProcess);
'@

$pastaDados = Join-Path $env:LOCALAPPDATA 'Spotify Carbon'
New-Item $pastaDados -ItemType Directory -Force | Out-Null
$arquivoEstado = Join-Path $pastaDados 'estado.txt'
$arquivoIntervalo = Join-Path $pastaDados 'intervalo.txt'
$log = Join-Path $pastaDados 'limpeza.log'

# lembra a escolha anterior (padrao: ligado, 10 segundos)
$ligado = $true
if (Test-Path $arquivoEstado) { $ligado = ((Get-Content $arquivoEstado -ErrorAction SilentlyContinue) -eq 'ligado') }
$intervalo = 10
if (Test-Path $arquivoIntervalo) {
    $lido = 0
    [int]::TryParse((Get-Content $arquivoIntervalo -ErrorAction SilentlyContinue), [ref]$lido) | Out-Null
    if (@(5, 10, 15, 30, 60) -contains $lido) { $intervalo = $lido }
}

$pastasCache = @(
    (Join-Path $env:LOCALAPPDATA 'Spotify\Browser\Cache'),
    (Join-Path $env:LOCALAPPDATA 'Spotify\Browser\Code Cache'),
    (Join-Path $env:LOCALAPPDATA 'Spotify\Browser\GPUCache')
)

function Limpar-Spotify {
    $liberado = 0
    foreach ($p in @(Get-Process Spotify -ErrorAction SilentlyContinue)) {
        try {
            $antes = $p.WorkingSet64
            [Win32.PsApi]::EmptyWorkingSet($p.Handle) | Out-Null
            $p.Refresh()
            $liberado += [math]::Max(0, $antes - $p.WorkingSet64)
        } catch { }
    }
    $apagado = 0
    foreach ($pasta in $pastasCache) {
        if (-not (Test-Path $pasta)) { continue }
        Get-ChildItem $pasta -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
            try { $tam = $_.Length; Remove-Item $_.FullName -Force -ErrorAction Stop; $apagado += $tam } catch { }
        }
    }
    if ($liberado -gt 0 -or $apagado -gt 0) {
        Add-Content $log ("{0} | ram={1:N0} MB | cache={2:N0} MB" -f (Get-Date -Format 'HH:mm:ss'), ($liberado/1MB), ($apagado/1MB)) -Encoding UTF8
        $linhas = @(Get-Content $log -ErrorAction SilentlyContinue)
        if ($linhas.Count -gt 400) { $linhas[-400..-1] | Set-Content $log -Encoding UTF8 }
    }
}

# icone (usa o .ico ao lado do script, carregado no tamanho EXATO da bandeja)
$caminhoIco = Join-Path $PSScriptRoot 'Spotify-Carbon-v3.ico'
if (-not (Test-Path $caminhoIco)) { $caminhoIco = Join-Path $PSScriptRoot 'Spotify-Carbon.ico' }
if (Test-Path $caminhoIco) {
    $tamBandeja = [System.Windows.Forms.SystemInformation]::SmallIconSize
    $icone = New-Object System.Drawing.Icon($caminhoIco, $tamBandeja.Width, $tamBandeja.Height)
} else { $icone = [System.Drawing.SystemIcons]::Application }

$bandeja = New-Object System.Windows.Forms.NotifyIcon
$bandeja.Icon = $icone
$bandeja.Text = 'Spotify Carbon'
$bandeja.Visible = $true

$menu = New-Object System.Windows.Forms.ContextMenuStrip
$itemLigado = New-Object System.Windows.Forms.ToolStripMenuItem('Ligado')
$itemDesligado = New-Object System.Windows.Forms.ToolStripMenuItem('Desligado')
$separador1 = New-Object System.Windows.Forms.ToolStripSeparator
$itemIntervalo = New-Object System.Windows.Forms.ToolStripMenuItem('Opções')
$separador2 = New-Object System.Windows.Forms.ToolStripSeparator
$itemSair = New-Object System.Windows.Forms.ToolStripMenuItem('Sair')
[void]$menu.Items.Add($itemLigado)
[void]$menu.Items.Add($itemDesligado)
[void]$menu.Items.Add($separador1)
[void]$menu.Items.Add($itemIntervalo)
[void]$menu.Items.Add($separador2)
[void]$menu.Items.Add($itemSair)
$bandeja.ContextMenuStrip = $menu

# submenu do intervalo: 5, 10, 15, 30 ou 60 segundos
$itensIntervalo = @{}
foreach ($seg in @(5, 10, 15, 30, 60)) {
    $it = New-Object System.Windows.Forms.ToolStripMenuItem("$seg segundos")
    $it.Tag = $seg
    $it.Add_Click({
        $script:intervalo = [int]$this.Tag
        $script:intervalo | Set-Content $script:arquivoIntervalo
        $script:timer.Interval = $script:intervalo * 1000
        & $script:atualizaMenu
    })
    [void]$itemIntervalo.DropDownItems.Add($it)
    $itensIntervalo[$seg] = $it
}

$atualizaMenu = {
    $itemLigado.Checked = $script:ligado
    $itemDesligado.Checked = -not $script:ligado
    foreach ($seg in $script:itensIntervalo.Keys) {
        $script:itensIntervalo[$seg].Checked = ($seg -eq $script:intervalo)
    }
    $bandeja.Text = 'Spotify Carbon - ' + $(if ($script:ligado) { 'ligado' } else { 'desligado' }) + " ($($script:intervalo)s)"
}
& $atualizaMenu

$itemLigado.Add_Click({
    $script:ligado = $true
    'ligado' | Set-Content $script:arquivoEstado
    & $script:atualizaMenu
})
$itemDesligado.Add_Click({
    $script:ligado = $false
    'desligado' | Set-Content $script:arquivoEstado
    & $script:atualizaMenu
})

$contexto = New-Object System.Windows.Forms.ApplicationContext
$itemSair.Add_Click({
    $script:bandeja.Visible = $false
    $script:bandeja.Dispose()
    $script:contexto.ThreadExit()
    [System.Windows.Forms.Application]::Exit()
})

# timer com o intervalo escolhido
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = $intervalo * 1000
$timer.Add_Tick({ if ($script:ligado) { Limpar-Spotify } })
$timer.Start()

[System.Windows.Forms.Application]::Run($contexto)
