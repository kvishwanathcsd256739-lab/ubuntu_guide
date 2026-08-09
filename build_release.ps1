# PowerShell Release Build Helper Script for Ubuntu Smart Tutor
# Run this script in the root repository directory to compile release bundles.

Write-Host "==============================================" -ForegroundColor DarkMagenta
Write-Host "    Ubuntu Smart Tutor Release Builder Tool   " -ForegroundColor Orange
Write-Host "==============================================" -ForegroundColor DarkMagenta
Write-Host ""

# Check if Flutter is on PATH
$flutterCheck = Get-Command flutter -ErrorAction SilentlyContinue
if (-not $flutterCheck) {
    Write-Error "Flutter executable not found on system PATH. Please check your Flutter SDK setup."
    Exit 1
}

Write-Host "Please select a compilation target:" -ForegroundColor Cyan
Write-Host "  [1] Compile Web Application (Vercel/GHPages)"
Write-Host "  [2] Compile Windows Desktop Executable (Native Win32)"
Write-Host "  [3] Compile Android Application APK"
Write-Host "  [4] Run Verification Test Suite"
Write-Host "  [5] Exit Builder"
Write-Host ""

$selection = Read-Host "Enter option number [1-5]"

switch ($selection) {
    "1" {
        Write-Host "Building Web Application release bundle..." -ForegroundColor Green
        flutter build web --release
        Write-Host ""
        Write-Host "Compilation complete! Release bundle is located in:" -ForegroundColor Green
        Write-Host "  ./build/web/" -ForegroundColor Yellow
    }
    "2" {
        Write-Host "Building Windows Desktop Native application..." -ForegroundColor Green
        flutter build windows --release
        Write-Host ""
        Write-Host "Compilation complete! Native executable is located in:" -ForegroundColor Green
        Write-Host "  ./build/windows/runner/Release/" -ForegroundColor Yellow
    }
    "3" {
        Write-Host "Building Android APK release bundle..." -ForegroundColor Green
        flutter build apk --release
        Write-Host ""
        Write-Host "Compilation complete! APK file is located in:" -ForegroundColor Green
        Write-Host "  ./build/app/outputs/flutter-apk/app-release.apk" -ForegroundColor Yellow
    }
    "4" {
        Write-Host "Running automated smoke test suites..." -ForegroundColor Green
        flutter test
    }
    "5" {
        Write-Host "Builder exit."
        Exit 0
    }
    default {
        Write-Host "Invalid option. Please run the script again." -ForegroundColor Red
        Exit 1
    }
}
