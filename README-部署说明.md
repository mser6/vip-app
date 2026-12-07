# VIP追剧助手 · 手机版（PWA）

## 一、固定访问地址

```
https://mser6.github.io/vip-app/
```

- 托管：GitHub Pages（免费、永久、HTTPS）
- 源码仓库：<https://github.com/mser6/vip-app>
- 部署方式：推送 `main` 分支 → GitHub Actions 自动发布（工作流 `.github/workflows/deploy.yml`）
- 手机打开后「添加到主屏幕」即为全屏独立应用

### 如何更新

改完文件后：

```powershell
cd D:\安装包归档\mobile
git add -A
git commit -m "update"
git push
```

约 1 分钟后线上生效。若页面没变化，把 `sw.js` 里的 `CACHE = "vipapp-v1"` 版本号 +1。

## 二、文件清单

| 文件 | 作用 |
|---|---|
| `index.html` | 单页应用，逻辑内联，无外部依赖 |
| `manifest.webmanifest` | PWA 配置：名称、图标、standalone 全屏、主题色 |
| `sw.js` | Service Worker，缓存壳层；仅作用于本站，跨域请求不介入 |
| `icon-192.png` / `icon-512.png` | 桌面图标（含 maskable 安全边距） |
| `qr-fixed.png` | **固定地址二维码**（推荐使用） |
| `qr-public.png` / `qr.png` | 旧二维码（临时隧道 / 局域网），已废弃 |
| `netlify.toml` | Netlify 备用部署配置（安全头、缓存策略） |
| `deploy-gh-pages.ps1` | 建仓 + 推送 + 开启 Pages 的自动化脚本 |
| `deploy-netlify.ps1` / `deploy-surge.ps1` | 备选托管一键部署 |

## 三、局域网本地调试

```powershell
cd D:\安装包归档\mobile
python -m http.server 8000 --bind 0.0.0.0
```

手机连同一 WiFi，访问 `http://<电脑局域网IP>:8000/`。
注意：局域网 http 下 PWA 的 standalone 不生效，只能当普通网页用。

## 四、常见问题

**页面没更新** → Service Worker 缓存优先。改 `sw.js` 的 `CACHE` 版本号，或在手机浏览器里清除站点数据。

**添加到主屏幕后还是浏览器样式** → 必须走 https 访问，`https://mser6.github.io/vip-app/` 已满足。

**Actions 部署失败** → 仓库 Settings → Pages → Source 必须是「GitHub Actions」；工作流需要 `pages: write` 与 `id-token: write` 权限（已在配置里声明）。

**想绑自己的域名** → 仓库 Settings → Pages → Custom domain，并在域名 DNS 加一条 CNAME 指向 `mser6.github.io`。

## 五、备选托管方案

| 方案 | 地址形态 | 说明 |
|---|---|---|
| Netlify Drop | `https://xxx.netlify.app` | 把 `mobile-deploy.zip` 拖到 app.netlify.com/drop |
| surge.sh | `https://自定义前缀.surge.sh` | 运行 `deploy-surge.ps1`，首次需设邮箱密码 |
| Cloudflare 命名隧道 | `https://自定义域名` | 需要自有域名，且依赖本机开机 |
