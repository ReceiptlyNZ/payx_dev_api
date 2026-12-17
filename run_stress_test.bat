@echo off
echo PayX API Stress Tester Demo
echo =============================
echo.
echo This will demonstrate the stress tester with your PayX API credentials.
echo.
echo Make sure to:
echo 1. Edit config.json with your real API key and serial number
echo 2. Or provide them as command line arguments
echo.
echo Example usage:
echo   node stress.js YOUR_API_KEY YOUR_SERIAL_NUMBER
echo.
echo The stress tester will:
echo - Test Terminal Data API with 100 concurrent requests
echo - Test Accept Signature, Merchant List, and Payment APIs for 30 seconds each
echo - Show detailed performance metrics and response times
echo - Save results to a timestamped JSON file
echo.
echo Press any key to continue or Ctrl+C to exit...
pause > nul
echo.
echo Starting stress test...
node stress.js %*
