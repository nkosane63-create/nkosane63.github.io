function Test-IsVM {
    $isVM = $false
    
    # Check computer model
    $model = (Get-WmiObject Win32_ComputerSystem).Model
    if ($model -match "Virtual|VMware|VirtualBox|KVM|QEMU|Hyper-V") {
        $isVM = $true
        Write-Host "[!] VM detected: $model" -ForegroundColor Yellow
    }
    
    # Check processors (VMs often have fewer)
    $procCount = (Get-WmiObject Win32_ComputerSystem).NumberOfLogicalProcessors
    if ($procCount -le 2) {
        $isVM = $true
        Write-Host "[!] Low CPU count: $procCount" -ForegroundColor Yellow
    }
    
    # Check for analysis tools
    $analysisTools = @("ProcessHacker", "Procmon", "Wireshark", "x64dbg", "ollydbg", "ImmunityDebugger")
    $runningProcesses = Get-Process | Select-Object -ExpandProperty Name
    
    foreach ($tool in $analysisTools) {
        if ($runningProcesses -contains $tool) {
            $isVM = $true
            Write-Host "[!] Analysis tool running: $tool" -ForegroundColor Red
            break
        }
    }
    
    return $isVM
}

function Invoke-SandboxEvasion {
    # Delay execution (sandboxes often timeout)
    $delay = Get-Random -Minimum 30000 -Maximum 90000  # 30-90 seconds
    Write-Host "[*] Delaying execution for $($delay/1000) seconds..." -ForegroundColor Cyan
    Start-Sleep -Milliseconds $delay
    
    # Check system uptime (sandboxes have low uptime)
    $uptime = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
    $uptimeDays = (New-TimeSpan -Start $uptime -End (Get-Date)).Days
    
    if ($uptimeDays -lt 1) {
        Write-Host "[!] Low uptime detected: $uptimeDays days" -ForegroundColor Yellow
        return $true
    }
    
    # Check for human activity (mouse movement, processes)
    $userProcesses = Get-Process | Where-Object {$_.ProcessName -match "chrome|firefox|word|excel|outlook"}
    if ($userProcesses.Count -eq 0) {
        Write-Host "[!] No user processes detected" -ForegroundColor Yellow
        return $true
    }
    
    return $false
}

function Obfuscate-Strings {
    param(
        [string]$InputString
    )
    
    # Simple obfuscation techniques
    
    # Method 1: Base64 encoding
    $base64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($InputString))
    
    # Method 2: Character substitution
    $chars = $InputString.ToCharArray()
    $obfuscated = ""
    foreach ($char in $chars) {
        $obfuscated += [char]($char -bxor 0x42)  # XOR with 0x42
    }
    
    # Method 3: Split string
    $split1 = $InputString.Substring(0, [Math]::Floor($InputString.Length/2))
    $split2 = $InputString.Substring([Math]::Floor($InputString.Length/2))
    
    return @{
        Base64 = $base64
        XOR = $obfuscated
        Split = @($split1, $split2)
    }
}
