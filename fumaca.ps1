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
    while (-not (Get-Resposta '/main.dart.js').Content.Contains($TextoNovo)) {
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
