Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Horizia App - Assets Setup Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Checking asset directories..." -ForegroundColor Yellow
if (!(Test-Path "assets\fonts")) { New-Item -ItemType Directory -Path "assets\fonts" -Force }
if (!(Test-Path "assets\sounds")) { New-Item -ItemType Directory -Path "assets\sounds" -Force }
if (!(Test-Path "assets\images")) { New-Item -ItemType Directory -Path "assets\images" -Force }

Write-Host ""
Write-Host "Asset directories are ready!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Download digital-7.ttf font to assets\fonts\" -ForegroundColor White
Write-Host "2. Add alarm sounds to assets\sounds\" -ForegroundColor White
Write-Host "3. Add app icon to assets\images\" -ForegroundColor White
Write-Host ""
Write-Host "See ASSETS_SETUP.md for detailed instructions." -ForegroundColor Cyan
Write-Host ""
Write-Host "Press any key to continue..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
