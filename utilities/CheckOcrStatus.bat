@echo off
REM OCR Diagnostic Tool
REM Checks OCR availability and shows status

echo.
echo ===============================================
echo   ItemManager - OCR Diagnostic Tool
echo ===============================================
echo.

set "AppFolder=%LOCALAPPDATA%\Programs\ItemManager"
set "DataFolder=%USERPROFILE%\Pictures\Item manager"

echo [Checking OCR Components...]
echo.

REM Check IronOCR
echo [1] IronOCR Engine:
if exist "%AppFolder%\IronOcr.dll" (
    echo     Status: INSTALLED
    for %%F in ("%AppFolder%\IronOcr.dll") do echo     Size: %%~zF bytes
    echo     Location: %AppFolder%\IronOcr.dll
    set IronOcrInstalled=1
) else (
    echo     Status: NOT FOUND
    echo     Location: %AppFolder%\IronOcr.dll
    set IronOcrInstalled=0
)
echo.

REM Check Tesseract
echo [2] Tesseract Engine:
if exist "%AppFolder%\Tesseract.dll" (
    echo     Status: INSTALLED
    for %%F in ("%AppFolder%\Tesseract.dll") do echo     Size: %%~zF bytes
    echo     Location: %AppFolder%\Tesseract.dll
    set TesseractInstalled=1
) else (
    echo     Status: NOT FOUND
    echo     Location: %AppFolder%\Tesseract.dll
    set TesseractInstalled=0
)
echo.

REM Check Tesseract Native DLLs
echo [3] Tesseract Native Libraries:
if exist "%AppFolder%\runtimes\win-x64\native\tesseract50.dll" (
    echo     Status: INSTALLED
    echo     Location: %AppFolder%\runtimes\win-x64\native\
    dir "%AppFolder%\runtimes\win-x64\native\*.dll" /b 2>nul
    set TesseractNativeInstalled=1
) else (
    echo     Status: NOT FOUND
    echo     Location: %AppFolder%\runtimes\win-x64\native\
    set TesseractNativeInstalled=0
)
echo.

REM Check Tesseract Data (eng.traineddata)
echo [4] Tesseract Language Data (tessdata):
set TessDataFound=0

REM Check data folder first
if exist "%DataFolder%\tessdata\eng.traineddata" (
    echo     Status: FOUND in Data Folder
    for %%F in ("%DataFolder%\tessdata\eng.traineddata") do (
        set /a SizeMB=%%~zF/1024/1024
        echo     Size: !SizeMB! MB
    )
    echo     Location: %DataFolder%\tessdata\eng.traineddata
    set TessDataFound=1
) else (
    echo     Data Folder: NOT FOUND
    echo     Location: %DataFolder%\tessdata\eng.traineddata
)

REM Check app folder
if exist "%AppFolder%\tessdata\eng.traineddata" (
    echo     Status: FOUND in App Folder
    for %%F in ("%AppFolder%\tessdata\eng.traineddata") do (
        set /a SizeMB=%%~zF/1024/1024
        echo     Size: !SizeMB! MB
    )
    echo     Location: %AppFolder%\tessdata\eng.traineddata
    set TessDataFound=1
) else (
    if !TessDataFound!==0 (
        echo     App Folder: NOT FOUND
        echo     Location: %AppFolder%\tessdata\eng.traineddata
    )
)

echo.
echo ===============================================
echo   OCR Status Summary
echo ===============================================
echo.

if !IronOcrInstalled!==1 (
    echo [PASS] IronOCR is AVAILABLE
    echo        - Fully portable OCR engine
    echo        - No external files needed
    echo        - Ready to use
    echo.
) else (
    echo [FAIL] IronOCR is NOT AVAILABLE
    echo        - IronOcr.dll not found
    echo        - Rebuild app with IronOCR package
    echo.
)

if !TesseractInstalled!==1 (
    if !TesseractNativeInstalled!==1 (
        if !TessDataFound!==1 (
            echo [PASS] Tesseract is AVAILABLE
            echo        - Tesseract engine installed
            echo        - Native libraries present
            echo        - Language data found
            echo        - Ready to use
            echo.
        ) else (
            echo [WARN] Tesseract is PARTIALLY AVAILABLE
            echo        - Engine and native libraries found
            echo        - Language data MISSING
            echo        - Download eng.traineddata required
            echo.
        )
    ) else (
        echo [FAIL] Tesseract is INCOMPLETE
        echo        - Engine found
        echo        - Native libraries MISSING
        echo        - Redeploy required
        echo.
    )
) else (
    echo [FAIL] Tesseract is NOT AVAILABLE
    echo        - Tesseract.dll not found
    echo        - Rebuild app with Tesseract package
    echo.
)

echo ===============================================
echo   Overall OCR Status
echo ===============================================
echo.

if !IronOcrInstalled!==1 (
    echo [SUCCESS] OCR is AVAILABLE via IronOCR
    echo.
    echo Your ItemManager can perform OCR scans!
    echo IronOCR will be used as the primary engine.
    echo.
) else (
    if !TesseractInstalled!==1 (
        if !TessDataFound!==1 (
            echo [SUCCESS] OCR is AVAILABLE via Tesseract
            echo.
            echo Your ItemManager can perform OCR scans!
            echo Tesseract will be used as the OCR engine.
            echo.
        ) else (
            echo [FAIL] OCR is NOT AVAILABLE
            echo.
            echo Tesseract is installed but missing language data.
            echo.
            echo QUICK FIX:
            echo Download: https://github.com/tesseract-ocr/tessdata/raw/main/eng.traineddata
            echo Save to: %DataFolder%\tessdata\eng.traineddata
            echo.
        )
    ) else (
        echo [FAIL] OCR is NOT AVAILABLE
        echo.
        echo No OCR engines are installed.
        echo.
        echo QUICK FIX:
        echo 1. Run DeployOcrFix.bat on development computer
        echo 2. Copy and extract the generated ZIP
        echo 3. Run Install.bat
        echo.
    )
)

echo ===============================================
echo.

REM Offer to download tessdata if only that's missing
if !IronOcrInstalled!==0 (
    if !TesseractInstalled!==1 (
        if !TessDataFound!==0 (
            echo.
            echo Would you like to download eng.traineddata now?
            echo This will enable Tesseract OCR functionality.
            echo.
            choice /C YN /M "Download tessdata now"
            if !errorlevel!==1 (
                echo.
                echo Downloading eng.traineddata...
                echo.
                
                if not exist "%DataFolder%\tessdata" (
                    mkdir "%DataFolder%\tessdata"
                )
                
                powershell -Command "& {Invoke-WebRequest -Uri 'https://github.com/tesseract-ocr/tessdata/raw/main/eng.traineddata' -OutFile '%DataFolder%\tessdata\eng.traineddata'}"
                
                if exist "%DataFolder%\tessdata\eng.traineddata" (
                    echo.
                    echo [SUCCESS] Downloaded eng.traineddata
                    echo OCR is now available!
                    echo.
                ) else (
                    echo.
                    echo [FAIL] Download failed
                    echo Please download manually from:
                    echo https://github.com/tesseract-ocr/tessdata/raw/main/eng.traineddata
                    echo.
                )
            )
        )
    )
)

echo Press any key to exit...
pause >nul
