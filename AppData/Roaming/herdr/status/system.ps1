# herdr status: CPU usage and used RAM. One script for both, because starting
# PowerShell is the expensive part.
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$cpu = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'").PercentProcessorTime
$os = Get-CimInstance Win32_OperatingSystem
$used = ($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1048576   # KB -> GB
$gb = $used.ToString('0.0', [cultureinfo]::InvariantCulture)
"$cpu% $([char]0x2502) $([char]0xEFC5) ${gb}G"
