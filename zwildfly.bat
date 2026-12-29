@echo off

REM ===============================
REM Forcer Java 1.8 pour WildFly 10
REM ===============================

set JAVA_HOME=C:\Program Files\Java\jdk1.8.0_66
set PATH=%JAVA_HOME%\bin;%PATH%

echo Java utilise :
java -version

echo.
echo Demarrage de WildFly 10...

call "D:\serveur\wildfly-10.1.0.Final\bin\standalone.bat"
