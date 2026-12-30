$RedeEsperada = "10.1.1."
$VersaoAtual  = "0.3"
$Owner        = "LucasDoCouto"
$Repo         = "alpha-dhcp-solution"
$UrlVersao    = "https://raw.githubusercontent.com/$Owner/$Repo/main/version.txt"
$UrlNovoExe   = "https://github.com/$Owner/$Repo/releases/latest/download/verificar-ip.exe"
$PastaUtils   = "C:\utils"
$ExeAtual     = "$PastaUtils\verificar-ip.exe"
$ExeTemp      = "$PastaUtils\verificar-ip.new"

Write-Host "+++++++++++++++++++++++++++++++++++++++++"
Write-Host "+ Ferramenta de solucao de rede         +"
Write-Host "+ Criada pelo Tecnico Lucas             +"
Write-Host "+ Alpha Solucoes - Uso Exclusivo        +"
Write-Host "+ Versao ${VersaoAtual}                            +"
Write-Host "+++++++++++++++++++++++++++++++++++++++++"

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
    return
}

if (-not (Test-RedeEsperada -Interfaces $Interfaces)) {
    Write-Host "IP fora da rede ${RedeEsperada}x. Executando release/renew de DHCP..." -ForegroundColor Yellow
    ipconfig /release | Out-Null
    Start-Sleep -Seconds 2
    ipconfig /renew | Out-Null
    Start-Sleep -Seconds 2

    $Interfaces = Get-IPsAtivos
    if (Test-RedeEsperada -Interfaces $Interfaces) {
        Write-Host "Deu certo! O IP foi atualizado para a rede ${RedeEsperada}x." -ForegroundColor Green
    } else {
        Write-Host "Nao foi possivel obter um IP na rede ${RedeEsperada}x. Tente novamente ou entre em contato com o suporte, junto com uma foto dessa tela." -ForegroundColor Red
    }
} else {
    Write-Host "O IP ja estava na rede ${RedeEsperada}x." -ForegroundColor Cyan
}

$IPAtual = ($Interfaces.IPAddress) -join ", "
Write-Host "seu ip: $IPAtual" -ForegroundColor Green

# --- Auto-atualizacao via GitHub Releases ---
try {
    Write-Host "verificando atualizacoes da ferramenta"
    $VersaoRemota = ([string](Invoke-RestMethod -Uri $UrlVersao -UseBasicParsing -TimeoutSec 5)).Trim()

    if ($VersaoRemota -and ($VersaoRemota -ne $VersaoAtual)) {
        Write-Host "Nova versao encontrada ($VersaoRemota). Baixando..." -ForegroundColor Yellow
        if (-not (Test-Path $PastaUtils)) {
            New-Item -Path $PastaUtils -ItemType Directory -Force | Out-Null
        }

        Invoke-WebRequest -Uri $UrlNovoExe -OutFile $ExeTemp -UseBasicParsing

        if ((Test-Path $ExeAtual) -and (Get-Process -Name "verificar-ip" -ErrorAction SilentlyContinue)) {
            $CmdTroca = "ping 127.0.0.1 -n 3 >nul & move /y `"$ExeTemp`" `"$ExeAtual`" & start `"`" `"$ExeAtual`""
            Start-Process -FilePath "cmd.exe" -ArgumentList "/c $CmdTroca" -WindowStyle Hidden
            Write-Host "Atualizacao aplicada. Reiniciando ferramenta..." -ForegroundColor Green
            return
        } else {
            Move-Item -Path $ExeTemp -Destination $ExeAtual -Force
            Write-Host "Atualizacao salva em $ExeAtual." -ForegroundColor Green
        }
    } else {
        Write-Host "Ferramenta ja esta na versao mais recente ($VersaoAtual)." -ForegroundColor Cyan
    }
} catch {
    Write-Warning "Nao foi possivel verificar atualizacoes agora: $($_.Exception.Message)"
}

Read-Host "Pressione Enter para sair"
