@echo off
rem First run only: puts a working copy of the merged splat in this folder. The one in kwong-home is never changed.
cd /d "%~dp0"
if exist "kwong-home-merged.spz" exit /b 0
if not exist "..\kwong-home-merged.spz" (
  echo Could not find kwong-home-merged.spz in the kwong-home folder.
  pause
  exit /b 1
)
echo Copying the splat into the site folder. This happens only once...
copy /b /y "..\kwong-home-merged.spz" "kwong-home-merged.spz.part" >nul || goto failed
ren "kwong-home-merged.spz.part" "kwong-home-merged.spz" || goto failed
exit /b 0
:failed
echo The copy did not finish. Check the free space on this drive, then try again.
pause
exit /b 1
