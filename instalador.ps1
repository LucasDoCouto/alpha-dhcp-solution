[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$d = 'C:\utils'
$e = "$d\verificar-ip.exe"
New-Item -Path $d -ItemType Directory -Force | Out-Null
Invoke-WebRequest -Uri 'https://github.com/LucasDoCouto/alpha-dhcp-solution/releases/latest/download/verificar-ip.exe' -OutFile $e -UseBasicParsing

$Desktop = [Environment]::GetFolderPath('Desktop')
$Shell   = New-Object -ComObject WScript.Shell
$Atalho  = $Shell.CreateShortcut((Join-Path $Desktop 'Verificar IP.lnk'))
$Atalho.TargetPath = $e
$Atalho.WorkingDirectory = $d
$Atalho.Save()
