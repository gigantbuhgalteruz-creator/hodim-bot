# Gigant agent — Wake-on-LAN (masofadan yoqish) uchun Windows sozlamasi. Har kompyuterda BIR MARTA, administrator
# PowerShell'da:   irm https://gigantbuxgalter.com/agent/wol.ps1 | iex
# Nima qiladi: kabel (Ethernet) tarmoq kartasida "Wake on Magic Packet" va o'chgan holatdan uyg'onishni yoqadi,
# kartaga kompyuterni uyg'otishga ruxsat beradi, "Tez ishga tushirish" (Fast Startup)ni o'chiradi.
# BIOS sozlamasi (Wake on LAN / Power On by PCI-E, ErP — Disabled) alohida, qo'lda yoqiladi.
$ErrorActionPreference = 'SilentlyContinue'
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    Write-Host "PowerShell'ni administrator sifatida oching (o'ng tugma -> Запуск от имени администратора)" -ForegroundColor Red
    return
}
$eth = @(Get-NetAdapter -Physical | Where-Object { $_.PhysicalMediaType -match '802\.3' })
if (-not $eth.Count) {
    Write-Host "Kabel (Ethernet) tarmoq kartasi topilmadi — Wake-on-LAN faqat kabel orqali ishlaydi." -ForegroundColor Red
    return
}
foreach ($a in $eth) {
    Write-Host "Tarmoq kartasi: $($a.InterfaceDescription)  MAC $($a.MacAddress)  holat: $($a.Status)"
    Set-NetAdapterPowerManagement -Name $a.Name -WakeOnMagicPacket Enabled
    # Drayver sozlamalari (nomi drayverga qarab har xil; borlari yoqiladi)
    foreach ($kw in '*WakeOnMagicPacket', 'S5WakeOnLan', 'EnablePME', '*WakeOnPattern') {
        if (Get-NetAdapterAdvancedProperty -Name $a.Name -RegistryKeyword $kw) {
            Set-NetAdapterAdvancedProperty -Name $a.Name -RegistryKeyword $kw -RegistryValue 1
        }
    }
    # "Energiya tejash" (Green/EEE) ba'zi kartalarda o'chganda uyg'onishga xalaqit beradi
    foreach ($kw in '*EEE', 'EEELinkAdvertisement', 'EnableGreenEthernet', 'PowerSavingMode') {
        if (Get-NetAdapterAdvancedProperty -Name $a.Name -RegistryKeyword $kw) {
            Set-NetAdapterAdvancedProperty -Name $a.Name -RegistryKeyword $kw -RegistryValue 0
        }
    }
    powercfg /deviceenablewake "$($a.InterfaceDescription)" | Out-Null
}
# Tez ishga tushirish (Fast Startup) o'chiriladi — aks holda "Завершение работы" to'liq o'chirmaydi va karta uxlab qoladi
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v HiberbootEnabled /t REG_DWORD /d 0 /f | Out-Null
Write-Host ""
Write-Host "Tayyor. Uyg'otishga ruxsat berilgan qurilmalar:" -ForegroundColor Green
powercfg /devicequery wake_armed
Write-Host ""
Write-Host "Endi BIOS'da Wake on LAN (Power On by PCI-E / PME) ni yoqing va ErP ni o'chiring." -ForegroundColor Yellow
