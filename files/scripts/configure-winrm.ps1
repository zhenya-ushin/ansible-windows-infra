# PowerShell script for WinRM configuration - Run as Administrator

# Enable PowerShell Remoting
Enable-PSRemoting -Force

# Set network profile to Private (required for WinRM)
Set-NetConnectionProfile -NetworkCategory Private

# Configure WinRM service
winrm set winrm/config/service '@{AllowUnencrypted="true"}'
winrm set winrm/config/service/auth '@{Basic="true"}'
winrm set winrm/config/client '@{AllowUnencrypted="true"}'
winrm set winrm/config/client/auth '@{Basic="true"}'

# Create HTTP listener
winrm delete winrm/config/listener?Address=*+Transport=HTTP 2>$null
winrm create winrm/config/listener?Address=*+Transport=HTTP

# Configure WinRM service
Set-Service -Name WinRM -StartupType Automatic
Start-Service WinRM

# Configure firewall
netsh advfirewall firewall add rule name="WinRM HTTP" dir=in action=allow protocol=TCP localport=5985

# Increase memory limits for WinRM
winrm set winrm/config/winrs '@{MaxMemoryPerShellMB="1024"}'
winrm set winrm/config/winrs '@{MaxProcessesPerShell="100"}'

# Restart WinRM service
Restart-Service WinRM

# Test WinRM configuration
winrm enumerate winrm/config/listener

Write-Host "WinRM configuration completed successfully!"
Write-Host "Test connection with: winrs -r:http://$(hostname):5985 -u:ansibleuser -p:TestPass123! ipconfig"
Write-Host "Or from Ansible: ansible-playbook test-connection.yml"
