Write-Host "+++++++++++++++++++++++++++++++++++++++++"
Write-Host "+ Ferramenta de solucao de rede         +"
Write-Host "+ Criada pelo Tecnico Lucas             +"
Write-Host "+ Alpha Solucoes - Uso Exclusivo        +"
Write-Host "+ Versao 0.1                            +"
Write-Host "+++++++++++++++++++++++++++++++++++++++++"


# Prefixo da rede esperada
$RedeEsperada = "10.1.1."

function Get-IPsAtivos {
    Get-NetIPAddress -AddressFamily IPv4 | Where-Object {
        $_.IPAddress -notlike "127.*" -and
        $_.IPAddress -notlike "169.254.*" -and
        (Get-NetAdapter -InterfaceIndex $_.InterfaceIndex -ErrorAction SilentlyContinue).Status -eq "Up"
    }
}

function Test-RedeEsperada {
    param([array]$Interfaces)
    foreach ($ip in $Interfaces) {
        if ($ip.IPAddress.StartsWith($RedeEsperada)) {
            return $true
        }
    }
    return $false
}

$Interfaces = Get-IPsAtivos

if (-not $Interfaces) {
    Write-Warning "Nenhuma interface de rede ativa com IPv4 encontrada."
    Read-Host "Pressione Enter para sair"
    exit 1
}

if (-not (Test-RedeEsperada -Interfaces $Interfaces)) {
    Write-Host "IP fora da rede ${RedeEsperada}x. Executando release/renew de DHCP..." -ForegroundColor Yellow
    ipconfig /release | Out-Null
    Start-Sleep -Seconds 2
    ipconfig /renew | Out-Null
    Start-Sleep -Seconds 2

    # Nova verificacao apos o renew
    $Interfaces = Get-IPsAtivos
    if (Test-RedeEsperada -Interfaces $Interfaces) {
        Write-Host "Deu certo! O IP foi atualizado para a rede ${RedeEsperada}x." -ForegroundColor Green
    } else {
        Write-Host "Nao foi possivel obter um IP na rede ${RedeEsperada}x. Tente novamente ou entre em contato com o suporte, junto com uma foto dessa tela." -ForegroundColor Red
    }
} else {
    Write-Host "O IP ja estava na rede ${RedeEsperada}x." -ForegroundColor Cyan
}

# Consulta final para exibir o IP atual e manter a janela aberta
$IPAtual = ($Interfaces.IPAddress) -join ", "
Write-Host "seu ip: $IPAtual" -ForegroundColor Green
Read-Host "Pressione Enter para sair"