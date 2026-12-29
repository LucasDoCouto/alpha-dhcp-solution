[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$d = 'C:\utils'
$e = "$d\verificar-ip.exe"
New-Item -Path $d -ItemType Directory -Force | Out-Null
Invoke-WebRequest -Uri 'https://github.com/LucasDoCouto/alpha-dhcp-solution/releases/latest/download/verificar-ip.exe' -OutFile $e -UseBasicParsing
$s = (New-Object -ComObject WScript.Shell).CreateShortcut("$env:USERPROFILE\Desktop\Verificar IP.lnk")
$s.TargetPath = $e
$s.WorkingDirectory = $d
$s.Save()
