# Automated Setup for Android SDK + JDK 17 (LTS)
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " جاري تثبيت OpenJDK 17 (LTS) المتوافق رسمياً مع Flutter... " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$sdkRoot = "C:\Android\sdk"
$jdkDir = "C:\Android\jdk-17"

# 1. Download & Setup JDK 17 if not already installed
if (-not (Test-Path "$jdkDir\bin\javac.exe")) {
    Write-Host "`n1. جاري تنزيل OpenJDK 17 من سيرفرات Microsoft..." -ForegroundColor Yellow
    $zipPath = "$env:TEMP\jdk17.zip"
    $url = "https://aka.ms/download-jdk/microsoft-jdk-17.0.12-windows-x64.zip"
    Invoke-WebRequest -Uri $url -OutFile $zipPath -UseBasicParsing
    
    Write-Host "2. جاري فك ضغط JDK 17 إلى $jdkDir..." -ForegroundColor Yellow
    $tempExtract = "$env:TEMP\jdk17-temp"
    if (Test-Path $tempExtract) { Remove-Item -Recurse -Force $tempExtract }
    Expand-Archive -Path $zipPath -DestinationPath $tempExtract -Force
    
    $extractedFolder = Get-ChildItem -Path $tempExtract -Directory | Select-Object -First 1
    if (Test-Path $jdkDir) { Remove-Item -Recurse -Force $jdkDir }
    Move-Item -Path $extractedFolder.FullName -Destination $jdkDir -Force
    Remove-Item -Recurse -Force $tempExtract -ErrorAction SilentlyContinue
    Remove-Item -Force $zipPath -ErrorAction SilentlyContinue
}

# 2. Configure Environment & Flutter to use JDK 17
Write-Host "`n3. ضبط مسار Java في Flutter..." -ForegroundColor Yellow
$env:JAVA_HOME = $jdkDir
[Environment]::SetEnvironmentVariable("JAVA_HOME", $jdkDir, "User")
& "C:\dev\flutter\bin\flutter.bat" config --jdk-dir $jdkDir

# 3. Configure Android SDK
Write-Host "4. ضبط مسار Android SDK..." -ForegroundColor Yellow
$env:ANDROID_HOME = $sdkRoot
$env:ANDROID_SDK_ROOT = $sdkRoot
[Environment]::SetEnvironmentVariable("ANDROID_HOME", $sdkRoot, "User")
[Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", $sdkRoot, "User")
& "C:\dev\flutter\bin\flutter.bat" config --android-sdk $sdkRoot

Write-Host "`n==========================================================" -ForegroundColor Green
Write-Host " تم تجهيز بيئة البناء بالكامل بنجاح 100%! " -ForegroundColor Green
Write-Host " جاري استخراج ملفات الـ APK الآن... " -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green

# 4. Build the APKs directly!
& "C:\dev\flutter\bin\flutter.bat" build apk --split-per-abi
