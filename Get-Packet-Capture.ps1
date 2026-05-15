$url = "https://2.na.dl.wireshark.org/win64/Wireshark-4.6.0-x64.exe"
$outputPath = "C:\Temp\Wireshark.exe"


if (Test-Path -Path $outputPath) {
    Write-Host "Wireshark installer found, skipping download.`n"
} else {
    Write-Host "Downloading Wireshark...`n"
    Invoke-WebRequest -Uri $url -OutFile $outputPath
}

Write-Host "Installing Wireshark, please wait..."
Start-Process -Filepath $outputPath -ArgumentList "/S" -Wait

Write-Host "Ensuring NPCAP was installed properly..."
$npcapCheck = Test-Path -Path "C:\Program Files\Npcap\Uninstall.exe"
if ($npcapCheck) {
    Write-Host "NPCAP found!`n"
} else {
    Write-Host "NPCAP was not installed by Wireshark. Manually installing...`n"
    Invoke-WebRequest -Uri "https://npcap.com/dist/npcap-1.84.exe" -OutFile "C:\temp\npcap.exe"
    Write-Host "Please follow the installation wizard. No changes need to be made. Click Next until installation is completed."
    Start-Process -Filepath "C:\Temp\npcap.exe" -Wait
}

Start-Process -Filepath "C:\Program Files\Wireshark\Wireshark.exe" -ArgumentList "-D"

Write-Host ""
$interface = Read-Host "Enter the number of the active network interface (usually either ""Wi-Fi"" or ""Ethernet"")."

Write-Host "WARNING! Please be ready to try loading the affected website or application. You will have 15 seconds."
Write-Host "If you are not able to navigate to the website or application in time, please run this script again.`n" 
Read-Host "Press Enter to continue when ready"
Write-Host "Starting packet capture for 15 seconds. Please attempt to use the problematic website or application now."
Start-Process -Filepath "C:\Program Files\Wireshark\tshark.exe" -ArgumentList "-i $interface -a duration:15 -w ""C:\capture.pcap""" -Wait
Write-Host "Packet capture complete. Please find the ""capture.pcap"" file in C:\ and attach it to the ticket.`n"
Write-Host "Uninstalling Wireshark and performing cleanup.`n"
Remove-Item -Path $outputPath
Remove-Item -Path "C:\Temp\npcap.exe"
Start-Process -Filepath "C:\Program Files\Wireshark\uninstall-wireshark.exe" -ArgumentList "/S" -Wait
if (Test-Path -Path "C:\Program Files\Npcap\Uninstall.exe") {
    Start-Process -Filepath "C:\Program Files\Npcap\Uninstall.exe" -ArgumentList "/S" -Wait
}
Read-Host "Cleanup complete. Press Enter to exit."