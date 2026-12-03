# Smoke test sem login, depois do deploy no Render.
#
#   .\fumaca.ps1                        # confere o que está no ar
#   .\fumaca.ps1 -TextoNovo "Pedidas para este show"
#       espera o app novo chegar (um texto que só existe na versão nova) e
#       então confere tudo.
#
# A parte com conta (duas contas, isolamento, reinício) continua em
# docs/DEPLOY_RENDER.md.
param(
    [string]$Endereco = 'https://tocaessaapp.onrender.com',
    [string]$TextoNovo,
    [int]$MinutosDeEspera = 15
)

$ErrorActionPreference = 'Stop'
$falhas = 0

function Get-Resposta([string]$Caminho) {
    try {
        Invoke-WebRequest "$Endereco$Caminho" -MaximumRedirection 0 `
            -SkipHttpErrorCheck -TimeoutSec 90
    } catch {
        $null
    }
}

# O app compilado grava acento como escape de JavaScript ("música" vira
# "m\xfasica"): procura o texto como foi digitado e também escapado.
function ConvertTo-TextoNoJs([string]$Texto) {
    -join ($Texto.ToCharArray() | ForEach-Object {
        $codigo = [int]$_
        if ($codigo -lt 128) { $_ }
        elseif ($codigo -lt 256) { '\x{0:x2}' -f $codigo }
        else { '\u{0:x4}' -f $codigo }
    })
}

function Test-VersaoNova([string]$Texto) {
    $app = (Get-Resposta '/main.dart.js')?.Content
    [bool]($app -and ($app.Contains($Texto) -or $app.Contains((ConvertTo-TextoNoJs $Texto))))
}

function Test-Passo([string]$Nome, [scriptblock]$Conferir) {
    $ok = & $Conferir
    if ($ok) { Write-Host "  ok    $Nome" -ForegroundColor Green }
    else { Write-Host "  FALHA $Nome" -ForegroundColor Red; $script:falhas++ }
}

Write-Host "Acordando $Endereco (o plano grátis pode levar 1 minuto)..."
$limite = (Get-Date).AddMinutes($MinutosDeEspera)
while ((Get-Resposta '/api/saude')?.StatusCode -ne 200) {
    if ((Get-Date) -gt $limite) { throw 'O servidor não respondeu a tempo.' }
    Start-Sleep -Seconds 10
}

if ($TextoNovo) {
    Write-Host "Esperando a versão nova (""$TextoNovo"" no app)..."
    while (-not (Test-VersaoNova $TextoNovo)) {
        if ((Get-Date) -gt $limite) { throw 'A versão nova não chegou a tempo.' }
        Start-Sleep -Seconds 20
    }
}

Write-Host 'Conferindo:'
Test-Passo 'saúde da API' { (Get-Resposta '/api/saude').Content -match '"ok"' }
Test-Passo 'página do app' { (Get-Resposta '/').Content -match 'flutter_bootstrap.js' }
Test-Passo 'app compilado' { (Get-Resposta '/main.dart.js').StatusCode -eq 200 }
Test-Passo '/tv leva à tela da TV' {
    (Get-Resposta '/tv').Headers.Location -match '#/tv'
}
Test-Passo '/a/{código} leva ao QR fixo' {
    (Get-Resposta '/a/TESTE1').Headers.Location -match '#/a/TESTE1'
}
Test-Passo 'show inexistente responde 404 sem login' {
    (Get-Resposta '/api/publico/apresentacoes/NAOEXISTE').StatusCode -eq 404
}
Test-Passo 'rota privada sem login é recusada' {
    (Get-Resposta '/api/apresentacoes').StatusCode -in 401, 403
}

if ($falhas -gt 0) { throw "$falhas passo(s) falharam." }
Write-Host 'Tudo certo.' -ForegroundColor Green
