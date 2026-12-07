# VIP追剧助手 · 手机版部署说明

## 一、当前可访问地址（临时）

```
https://5e6e78f9032682.app.lhr.life
```

由本机 `python -m http.server 8000` + SSH 反向隧道（localhost.run）临时映射到公网。

**特性与限制**

- 电脑必须开机且两个后台任务在跑，关机即失效；
- 免费隧道域名会定期轮换，换域名后需重新生成二维码；
- 免费带宽被限速（约 1 秒延迟），打开首屏约 2–4 秒；
- 页面本身是纯静态文件，不含任何个人信息。

## 二、长期方案（推荐，一次搞定永久可用）

### 方案 A：Netlify Drop（最快，约 30 秒，永久免费 HTTPS）

1. 打开 <https://app.netlify.com/drop>
2. 把 `mobile-deploy.zip` 直接拖进页面（或拖 `mobile` 文件夹）
3. 拿到形如 `https://随机名.netlify.app` 的地址，永久有效
4. 手机打开该地址 → 添加到主屏幕

无需注册即可先试；注册后可在 Site settings 里改成好记的域名。

### 方案 B：GitHub Pages

```powershell
cd D:\安装包归档\mobile
git init
git add .
git commit -m "feat: VIP追剧助手 PWA"
git branch -M main
git remote add origin https://github.com/你的用户名/vip-app.git
git push -u origin main
```

仓库 **Settings → Pages → Source: main / (root) → Save**，
稍等 1 分钟访问 `https://你的用户名.github.io/vip-app/`。

### 方案 C：Cloudflare 命名隧道（用自己域名，稳定）

```powershell
cloudflared tunnel login
cloudflared tunnel create vip-app
cloudflared tunnel route dns vip-app vip.你的域名.com
cloudflared tunnel run --url http://127.0.0.1:8000 vip-app
```

（`cloudflared` 已装好在 `C:\Program Files (x86)\cloudflared\`）

## 三、文件清单

| 文件 | 作用 |
|---|---|
| `index.html` | 单页应用，全部逻辑内联，无外部依赖 |
| `manifest.webmanifest` | PWA 配置：名称、图标、standalone 全屏 |
| `sw.js` | Service Worker，缓存壳层，仅作用于本站，跨域不介入 |
| `icon-192.png` / `icon-512.png` | 桌面图标（含 maskable 内边距） |
| `qr.png` | 局域网地址二维码（10.20.66.187:8000） |
| `qr-public.png` | 公网地址二维码 |

## 四、局域网本地使用（不依赖公网）

```powershell
cd D:\安装包归档\mobile
python -m http.server 8000 --bind 0.0.0.0
```

手机连同一 WiFi，访问 `http://<电脑局域网IP>:8000/`。

## 五、常见问题

**手机打不开** → Windows 防火墙拦截入站，放行 Python 的 8000 端口。

**添加到主屏幕后还是浏览器样子** → 必须通过 https（或 localhost）访问，PWA 的 standalone 才会生效；局域网 http 只能当书签用。

**改了页面不生效** → Service Worker 缓存优先，`sw.js` 里的 `CACHE` 版本号改一下（如 `vipapp-v2`），再刷新。
