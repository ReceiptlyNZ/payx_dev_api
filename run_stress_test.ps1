Write-Host "PayX API Stress Tester Demo" -ForegroundColor Cyan
Write-Host "=============================" -ForegroundColor Cyan
Write-Host ""
Write-Host "This will demonstrate the stress tester with your PayX API credentials." -ForegroundColor Yellow
Write-Host ""
Write-Host "Make sure to:" -ForegroundColor Green
Write-Host "1. Edit config.json with your real API key and serial number" -ForegroundColor White
Write-Host "2. Or provide them as command line arguments" -ForegroundColor White
Write-Host ""
Write-Host "Example usage:" -ForegroundColor Green
Write-Host "   node stress.js YOUR_API_KEY YOUR_SERIAL_NUMBER" -ForegroundColor White
Write-Host ""
Write-Host "The stress tester will:" -ForegroundColor Green
Write-Host "- Test Terminal Data API with 100 concurrent requests" -ForegroundColor White
Write-Host "- Test Accept Signature, Merchant List, and Payment APIs for 30 seconds each" -ForegroundColor White
Write-Host "- Show detailed performance metrics and response times" -ForegroundColor White
Write-Host "- Save results to a timestamped JSON file" -ForegroundColor White
Write-Host ""
Write-Host "Press any key to continue or Ctrl+C to exit..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
Write-Host ""
Write-Host "Starting stress test..." -ForegroundColor Green

if ($args.Count -gt 0) {
    node stress.js $args
} else {
    node stress.js
}
