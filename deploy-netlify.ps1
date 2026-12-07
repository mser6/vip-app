# 一键部署到 Netlify（拿到形如 https://xxx.netlify.app 的固定地址）
# 用法：
#   1) 首次：npx netlify-cli login          （浏览器点一下授权）
#   2) 运行本脚本：.\deploy-netlify.ps1
#   3) 想固定域名：登录 app.netlify.com -> Site settings -> Change site name

$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.Encoding]::UTF8

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $here
try {
    if (-not (Get-Command npx -ErrorAction SilentlyContinue)) {
        throw '未找到 npx，请先安装 Node.js：winget install OpenJS.NodeJS.LTS'
    }

    Write-Host '检查 Netlify 登录状态...' -ForegroundColor Cyan
    npx --yes netlify-cli@latest status
    if ($LASTEXITCODE -ne 0) {
        Write-Host '未登录，开始授权（浏览器会弹出）...' -ForegroundColor Yellow
        npx --yes netlify-cli@latest login
    }

    Write-Host '开始部署...' -ForegroundColor Cyan
    npx --yes netlify-cli@latest deploy --prod --dir . --message "deploy $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    if ($LASTEXITCODE -ne 0) { throw '部署失败，见上方输出' }

    Write-Host ''
    Write-Host '部署完成。上面的 Website URL 就是固定地址。' -ForegroundColor Green
    Write-Host '去掉末尾随机哈希后（如 https://xxx.netlify.app），长期不变。' -ForegroundColor Green
}
finally {
    Pop-Location
}
