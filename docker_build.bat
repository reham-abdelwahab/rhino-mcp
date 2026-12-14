@echo off
echo ================================================================
echo  Building the rhino-mcp Docker image
echo  (Docker Desktop must be running first)
echo ================================================================
echo.
cd /d "%~dp0rhino_mcp"
docker build -t rhino-mcp .
echo.
if %ERRORLEVEL%==0 (
    echo ================================================================
    echo  Build succeeded. Image "rhino-mcp" is ready.
    echo  Now add the rhino entry to claude_desktop_config.json ^(see Claude's
    echo  chat message^), then restart Claude Desktop.
    echo ================================================================
) else (
    echo Build failed - see the error above and paste it to Claude.
)
pause
