# PowerShell script to upload files to server
# Скрипт для загрузки файлов на сервер

$VPS_HOST = "217.107.34.231"
$VPS_PORT = 49290
$VPS_USER = "root"
$VPS_PASSWORD = "Nitro@1941"
$PROJECT_DIR = "/opt/projects/postopus2"

Write-Host "Uploading Postopus2 project files to server..." -ForegroundColor Green

# Function to upload file
function Upload-File {
    param(
        [string]$LocalFile,
        [string]$RemoteFile
    )
    
    if (Test-Path $LocalFile) {
        Write-Host "Uploading: $LocalFile -> $RemoteFile" -ForegroundColor Yellow
        
        $securePassword = ConvertTo-SecureString $VPS_PASSWORD -AsPlainText -Force
        $credential = New-Object System.Management.Automation.PSCredential($VPS_USER, $securePassword)
        
        try {
            $session = New-PSSession -ComputerName $VPS_HOST -Port $VPS_PORT -Credential $credential -ErrorAction Stop
            Copy-Item -Path $LocalFile -Destination $RemoteFile -ToSession $session
            Remove-PSSession $session
            Write-Host "SUCCESS: $LocalFile uploaded" -ForegroundColor Green
        }
        catch {
            Write-Host "ERROR: Failed to upload $LocalFile - $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    else {
        Write-Host "WARNING: File not found: $LocalFile" -ForegroundColor Yellow
    }
}

# Function to upload directory
function Upload-Directory {
    param(
        [string]$LocalDir,
        [string]$RemoteDir
    )
    
    if (Test-Path $LocalDir) {
        Write-Host "Uploading directory: $LocalDir -> $RemoteDir" -ForegroundColor Yellow
        
        $securePassword = ConvertTo-SecureString $VPS_PASSWORD -AsPlainText -Force
        $credential = New-Object System.Management.Automation.PSCredential($VPS_USER, $securePassword)
        
        try {
            $session = New-PSSession -ComputerName $VPS_HOST -Port $VPS_PORT -Credential $credential -ErrorAction Stop
            Copy-Item -Path $LocalDir -Destination $RemoteDir -ToSession $session -Recurse
            Remove-PSSession $session
            Write-Host "SUCCESS: $LocalDir uploaded" -ForegroundColor Green
        }
        catch {
            Write-Host "ERROR: Failed to upload $LocalDir - $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    else {
        Write-Host "WARNING: Directory not found: $LocalDir" -ForegroundColor Yellow
    }
}

# Upload main files
Write-Host "Uploading main files..." -ForegroundColor Cyan
Upload-File "docker-compose-postopus2.yml" "$PROJECT_DIR/docker-compose.yml"
Upload-File "env.example" "$PROJECT_DIR/.env"
Upload-File "README.md" "$PROJECT_DIR/README.md"
Upload-File "DEPLOYMENT.md" "$PROJECT_DIR/DEPLOYMENT.md"

# Upload directories
Write-Host "Uploading directories..." -ForegroundColor Cyan
Upload-Directory "configs" "$PROJECT_DIR/"
Upload-Directory "backend" "$PROJECT_DIR/"
Upload-Directory "frontend" "$PROJECT_DIR/"

Write-Host "Upload completed!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Connect to server: ssh -p $VPS_PORT $VPS_USER@$VPS_HOST" -ForegroundColor White
Write-Host "2. Navigate to project: cd $PROJECT_DIR" -ForegroundColor White
Write-Host "3. Configure .env file" -ForegroundColor White
Write-Host "4. Start project: docker-compose up -d" -ForegroundColor White