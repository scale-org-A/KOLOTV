@echo off
echo ==============================
echo   RESET BASE ORACLE KOLOTV
echo ==============================

set CONTAINER=oracle
set DUMP_PATH="D:\L3\Mr Tahiana\kolotv\kolotv\kolo db\git\kolo0107.dmp"
set DUMP_NAME=kolo0107.dmp

echo.
echo --- Suppression utilisateur KOLOTV ---
docker exec -i %CONTAINER% bash -c "echo \"drop user kolotv cascade;\" | sqlplus -s sys/oracle as sysdba"

echo.
echo --- Copie du dump dans le conteneur ---
docker cp %DUMP_PATH% %CONTAINER%:/tmp/%DUMP_NAME%

echo.
echo --- Création utilisateur KOLOTV ---
docker exec -i %CONTAINER% bash -c "echo \"create user kolotv identified by kolotv; grant connect, resource, dba to kolotv;\" | sqlplus -s sys/oracle as sysdba"

echo.
echo --- Import du dump ---
docker exec -it %CONTAINER% imp kolotv/kolotv file=/tmp/%DUMP_NAME% full=y

echo.
echo ==============================
echo      FIN DU RESET 🎉
echo ==============================
pause
