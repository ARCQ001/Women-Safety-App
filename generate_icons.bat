@echo off
echo Generating Zyguard App Icons...

REM Install cairosvg if not already installed
pip install cairosvg

REM Run the Python script to generate PNG files
python create_png_icons.py

REM Generate Flutter launcher icons
flutter pub get
flutter pub run flutter_launcher_icons:main

echo.
echo Icons generated successfully!
echo You can now build your app with the new icons.
pause