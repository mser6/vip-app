# 一键部署到 surge.sh（免费固定子域名，无需信用卡）
# 用法：
#   1) 首次会提示输入邮箱 + 自设密码（就是注册账号，无邮箱验证环节）
#   2) 之后每次 .\deploy-surge.ps1 即可更新
#   3) 域名可任意改成未被占用前缀

param(
    [string]$Domain = 'vip-zhuiju.surge.sh'
)

$ErrorActionPreference = 'Stop'
$OutputEncoding = [Console]::OutputEncoding = [Text.Encoding]::UTF8

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $here
try {
    if (-not (Get-Command npx -ErrorAction SilentlyContinue)) {
        throw '未找到 npx，请先安装 Node.js：winget install OpenJS.NodeJS.LTS'
    }

    Write-Host "目标地址：https://$Domain" -ForegroundColor Cyan
    npx --yes surge@latest . $Domain
    if ($LASTEXITCODE -ne 0) { throw '部署失败，见上方输出' }

    Write-Host ''
    Write-Host "完成：https://$Domain" -ForegroundColor Green
    Write-Host '浏览器打开确认后，把该地址做成二维码即可。' -ForegroundColor Green
}
finally {
    Pop-Location
}
