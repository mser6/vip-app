# 一键创建 GitHub 仓库并推送，随后开启 Pages（固定地址：https://<用户名>.github.io/<仓库名>/）
# 用法：
#   $env:GH_TOKEN = 'ghp_xxxxxxxx'        # 只需 repo 权限的经典令牌，或 fine-grained token（勾 Contents/Pages/Workflows 写权限）
#   .\deploy-gh-pages.ps1 -Owner 你的用户名 -Repo vip-app
# 注意：仓库名如果就叫 <用户名>.github.io，地址会变成 https://<用户名>.github.io/ 根路径

param(
    [Parameter(Mandatory = $true)][string]$Owner,
    [string]$Repo = 'vip-app',
    [string]$Token = $env:GH_TOKEN,
    [string]$Branch = 'main'
)

$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.Encoding]::UTF8

if (-not $Token) { throw '缺少令牌：请先设置 $env:GH_TOKEN，或在参数里传 -Token' }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw '未找到 git，请先安装：winget install Git.Git' }

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $here
try {
    $api = @{
        'Authorization'        = "Bearer $Token"
        'Accept'               = 'application/vnd.github+json'
        'X-GitHub-Api-Version' = '2022-11-28'
        'User-Agent'           = 'dsh-deploy'
    }

    # 1) 建仓库（已存在则忽略）
    Write-Host "检查仓库 $Owner/$Repo ..." -ForegroundColor Cyan
    try {
        Invoke-RestMethod -Method Get -Uri "https://api.github.com/repos/$Owner/$Repo" -Headers $api | Out-Null
        Write-Host '仓库已存在，跳过创建' -ForegroundColor Yellow
    }
    catch {
        $body = @{ name = $Repo; private = $false; auto_init = $false } | ConvertTo-Json
        Invoke-RestMethod -Method Post -Uri 'https://api.github.com/user/repos' -Headers $api -Body $body -ContentType 'application/json' | Out-Null
        Write-Host '仓库已创建' -ForegroundColor Green
    }

    # 2) 初始化并推送
    if (-not (Test-Path '.git')) { git init | Out-Null }
    git add -A
    git -c user.name='deploy' -c user.email='deploy@local' commit -m "deploy: $(Get-Date -Format 'yyyy-MM-dd HH:mm')" 2>$null
    git branch -M $Branch
    git remote remove origin 2>$null
    git remote add origin "https://x-access-token:$Token@github.com/$Owner/$Repo.git"
    git push -u origin $Branch --force

    # 3) 开启 Pages（用 Actions 作为源，配合 .github/workflows/deploy.yml）
    Write-Host '开启 GitHub Pages ...' -ForegroundColor Cyan
    $pagesBody = @{ build_type = 'workflow' } | ConvertTo-Json
    try {
        Invoke-RestMethod -Method Post -Uri "https://api.github.com/repos/$Owner/$Repo/pages" -Headers $api -Body $pagesBody -ContentType 'application/json' | Out-Null
        Write-Host 'Pages 已启用' -ForegroundColor Green
    }
    catch {
        Invoke-RestMethod -Method Put -Uri "https://api.github.com/repos/$Owner/$Repo/pages" -Headers $api -Body $pagesBody -ContentType 'application/json' | Out-Null
        Write-Host 'Pages 已更新配置' -ForegroundColor Green
    }

    Write-Host ''
    Write-Host "推送完成。约 1 分钟后访问：https://$Owner.github.io/$Repo/" -ForegroundColor Green
    Write-Host '可在仓库 Actions 页查看部署进度。' -ForegroundColor Green
}
finally {
    Pop-Location
}
