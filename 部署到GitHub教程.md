# 星钻圣诞树・部署到 GitHub Pages 详细教程

> 目标：把这份本地站点挂到 
>
> `https://<你的用户名>.github.io/<仓库名>/`
>
> ，别人点链接就能看。
> 项目目录：
>
> `C:\Users\26567\Doubao\chats\2026-12-24\new-chat\diamond-starlight-tree`
> 本项目是纯静态站点（HTML/CSS/JS + 本地 vendor 依赖），
>
> **不需要任何构建命令**
>
> ，推上去就能跑。



***

## 零、先决定要部署哪个版本



| 版本   | 文件                                                         | 上线后效果                                     | 推荐场景        |
| ---- | ---------------------------------------------------------- | ----------------------------------------- | ----------- |
| 完整版  | `index.html` + `js/` + `vendor/` + `assets/` + `style.css` | 全部功能，**含摄像头手势识别**（Pages 走 https，wasm 能加载） | 首选          |
| 单文件版 | `星钻圣诞树-单文件版.html`（部署时改名 `index.html`）                      | 除手势外全部可用，只有 3.6 MB 一个文件                   | 只想传一个文件、图省事 |

**建议用完整版**：GitHub Pages 用 https，手势能正常工作；单文件版在 https 下也拿不到 `vendor/` 里的模型，手势依然不可用。



***

## 路线 A：网页上传（零命令行，最省心）

适合：不想碰终端。缺点：30 多个文件要拖一次，之后每次更新都得重传。



1. 打开 [https://github.com](https://github.com)，登录后点右上角 `+` → **New repository**。

2. Repository name 填 `diamond-starlight-tree`（建议英文，URL 会用到）。

3. 可见性选 **Public**（私有仓库用 Pages 需要付费 Pro）。

4. **不要**勾 "Add a README file"（避免和本地 README 冲突），直接 **Create repository**。

5. 进入空仓库页，点 **uploading an existing file**（或 `Add file` → `Upload files`）。

6. 在文件资源管理器里打开 `...\new-chat\diamond-starlight-tree`，**全选里面所有文件和文件夹**（`assets`、`js`、`vendor`、`photos`、`index.html`、`style.css`、`README.md`、`LICENSE`、两个 bat/command、`使用说明.md` 等），直接拖进浏览器上传区。

* 注意：拖的是**文件夹里的内容**，不是把整个文件夹再套一层；GitHub 会保留子目录层级。

* `vendor` 有 16 MB 模型文件，上传要等一会儿。

1. 页面底部 Commit changes 填一句说明（如 `feat: 星钻圣诞树`），点 **Commit changes**。

2. 仓库 → **Settings** → 左侧 **Pages** →

* Source: **Deploy from a branch**

* Branch: **main**，目录 **/ (root)**

* 点 **Save**

1. 等 1–5 分钟（可在仓库 **Actions** 页看 `pages build and deployment` 跑完），访问：

   `https://<你的用户名>.github.io/diamond-starlight-tree/`



***

## 路线 B：Git 命令行（推荐，后续更新最方便）

本机已装 Git 2.56，下面命令直接可用。**注意：第一次用要先配置身份，否则 commit 会报错。**

### 1. 配置 Git 身份（只需一次）



```
git config --global user.name "你的名字或GitHub昵称"
git config --global user.email "你的GitHub注册邮箱"
```

### 2. GitHub 上建空仓库

同路线 A 的第 1–4 步：仓库名 `diamond-starlight-tree`、**Public**、不勾 README。

建好后页面上会显示 `https://github.com/<用户名>/diamond-starlight-tree.git`，复制备用。

### 3. 本地初始化并提交



```
cd "C:\Users\26567\Doubao\chats\2026-12-24\new-chat\diamond-starlight-tree"

git init
git add .
git commit -m "feat: 星钻圣诞树本地化版本"
git branch -M main
git remote add origin https://github.com/<你的用户名>/diamond-starlight-tree.git
git push -u origin main
```

首次 `push` 会弹出登录窗口（Git Credential Manager）：



* 选 **Sign in with your browser**，浏览器里登录 GitHub 并授权即可；

* 或者用 **Personal Access Token**：GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token，勾 `repo` 权限，复制 `ghp_xxx` 当作密码粘贴。

推送成功后刷新仓库页面，应能看到全部文件。

### 4. 开启 Pages

仓库 → **Settings** → **Pages** → Source 选 `Deploy from a branch` → Branch `main` + 目录 `/ (root)` → **Save**。

等 Actions 里构建完成后访问：

`https://<你的用户名>.github.io/diamond-starlight-tree/`

### 5. 以后改内容怎么更新



```
cd "C:\Users\26567\Doubao\chats\2026-12-24\new-chat\diamond-starlight-tree"
git add -A
git commit -m "update: 改了点什么"
git push
```

Pages 会自动重新构建，1–2 分钟后线上就更新了（浏览器按 `Ctrl+F5` 强刷）。



***

## 路线 C：GitHub Desktop 图形化（怕命令行就用这个）



1. 下载安装 [https://desktop.github.com/](https://desktop.github.com/)，登录 GitHub 账号。

2. `File` → `Add local repository` → 选 `...\new-chat\diamond-starlight-tree`。

3. 提示不是 Git 仓库时点 **create a repository**。

4. 左下角填提交说明 → **Commit to main**。

5. 右上 **Publish repository** → **取消勾选 "Keep this code private"**（否则 Pages 要付费）→ Publish。

6. 回网页版仓库 Settings → Pages，按路线 B 第 4 步开 Pages。



***

## 常见坑与排查



| 现象                                                               | 原因                                        | 处理                                                                                                              |
| ---------------------------------------------------------------- | ----------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| 打开是 404                                                          | Pages 还没构建完 / 分支目录选错 / 根目录没有 `index.html` | 等 3–5 分钟；确认 Settings 里是 `main` + `/ (root)`；确认仓库根目录就是 `index.html`，不是 `diamond-starlight-tree/index.html` 这样的双层 |
| 页面全黑只有文字和按钮                                                      | 用 `file://` 直接打开了多文件版                     | 必须用 `https://...github.io/...` 或本地 `http://127.0.0.1:8932/`                                                     |
| 推不上去：`Authentication failed`                                     | 密码方式已废弃                                   | 用浏览器登录授权，或生成 PAT 当密码                                                                                            |
| `Updates were rejected` / `remote contains work you do not have` | 网页上先建了 README 等文件                         | `git pull --rebase origin main` 再 `git push`                                                                    |
| 手势按钮提示不可用                                                        | 部署的是单文件版，没有 `vendor/` 模型                  | 换完整版部署                                                                                                          |
| `photos` 里照片没上去                                                  | `.gitignore` 忽略了 `photos/*`（保护隐私）         | 确实要公开就 `git add -f photos/你要的图.jpg`，或删掉 `.gitignore` 里那两行                                                       |
| 中文文件名显示乱码或 404                                                   | URL 需要百分号编码                               | 浏览器里直接点仓库文件即可，不影响页面运行                                                                                           |
| 想强制原样发布、不让 Jekyll 处理                                             | —                                         | 在仓库根目录新建空文件 `.nojekyll` 再推一次                                                                                    |



***

## 上线后自检清单



* [ ] 打开 `https://<用户名>.github.io/diamond-starlight-tree/`，约 11 秒点亮动画正常播完

* [ ] `✦ 菜单` 能展开，四个主题、四种粒子形态可切换

* [ ] `☄` 银河雨、`✺` 烟花能触发

* [ ] `＋ 添加回忆照片` 能选图、照片挂上树，刷新后仍在（存访客本机 IndexedDB）

* [ ] 点 `✋ 手势控制` 浏览器弹摄像头授权，允许后手掌能聚拢 / 散开树（完整版才有）

* [ ] 手机上打开也正常（页面已做 viewport 适配）



***

## 版权与合规

原项目 MIT 协议，保留 `LICENSE` 与原仓库链接即可；`README.md` 里的原作者署名不要删。