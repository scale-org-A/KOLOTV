@echo off

set JAVA_HOME=C:\Program Files\Java\jdk1.8.0_66
set PATH=%JAVA_HOME%\bin;%PATH%

echo Java utilise :
java -version

echo.
echo Lancement du build Ant...
ant -f build.xml

echo.
echo Fin du script.
pause
