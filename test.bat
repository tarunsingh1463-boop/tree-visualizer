@echo off
cd /d "%~dp0"
if not exist bin mkdir bin
javac -encoding UTF-8 -d bin -sourcepath src src\Main.java src\test\ModelTest.java
if errorlevel 1 (
    echo Compilation failed.
    pause
    exit /b 1
)
java -cp bin test.ModelTest
pause