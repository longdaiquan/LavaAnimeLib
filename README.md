# 🔥 熔岩番剧库 LavaAnimeLib — 自部署 Docker 版

> 基于 [LavaAnimeLibServerV2](https://github.com/MomijiNyan/LavaAnimeLibServerV2) 和 [LavaAnimeLibWeb](https://github.com/MomijiNyan/LavaAnimeLibWeb) 的 Docker 自部署版本。
>
> 原作者：**MomijiNyan (紅葉喵)** / [GitHub](https://github.com/MomijiNyan)

原项目 V2 不支持自行部署，本项目添加了完整的 Docker Compose 部署支持，适配 NAS / 家庭服务器环境。

---

## 📑 目录

- [项目介绍](#-项目介绍)
- [架构概览](#-架构概览)
- [快速开始](#-快速开始)
- [配置说明](#-配置说明)
- [添加番剧](#-添加番剧)
- [日常维护](#-日常维护)
- [已知问题和修复记录](#-已知问题和修复记录)
- [致谢](#-致谢)

---

## 📖 项目介绍

LavaAnimeLib 是一个自托管的番剧媒体库管理系统，提供以下功能：

- 🎬 **番剧管理** — 按年份/类型自动分类，从 [Bangumi 番组计划](https://bgm.tv/) 拉取元数据和封面
- 📺 **在线播放** — 浏览器直接播放视频，支持进度记忆、多字幕、倍速播放
- 📁 **AList 集成** — 通过 [AList](https://alist.nn.ci/) 管理视频文件，支持多种存储后端
- 👤 **用户系统** — 注册/登录、追番、观看历史、邀请码
- 📱 **PWA 支持** — 可安装为手机/桌面应用
- 🌙 **深色模式** — 跟随系统自动切换
- 📊 **QQ 通知** — 新番入库自动推送（可选，支持 Mirai / OneBot）

### 技术栈

| 层级 | 技术 |
|------|------|
| **前端** | Nuxt 3 + Vue 3 + Naive UI + Tailwind CSS |
| **后端** | Express 4 + Prisma 5 + MySQL 8 |
| **文件管理** | AList |
| **反向代理** | Nginx |
| **部署** | Docker Compose |

---

## 🏗️ 架构概览

```
                        ┌─────────────────┐
                        │     Nginx       │ :8580 (统一入口)
                        │  反向代理 + gzip │
                        └──┬──────┬──┬───┘
                           │      │  │
              ┌────────────▼┐  ┌──▼──────┐  ┌────────────▼┐
              │   前端 Web   │  │ 后端 API │  │ AList 代理  │
              │  Nuxt3 SPA  │  │ Express  │  │ /d/ + /api/ │
              │  :3000(内)  │  │ :8090    │  │             │
              └─────────────┘  └──┬──────┘  └─────────────┘
                                  │               │
                    ┌─────────────▼───────┐  ┌────▼────────┐
                    │      MySQL 8.0      │  │   AList     │ :5244
                    │  utf8mb4 字符集     │  │  文件管理器  │
                    │  :3306 (仅内部)     │  │             │
                    └─────────────────────┘  └──┬──────────┘
                                               │
                                          ┌────▼──────────┐
                                          │  media/       │
                                          │  番剧视频文件  │
                                          └───────────────┘
```

### 服务端口说明

| 服务 | 端口 | 说明 |
|------|------|------|
| **Nginx** | `8580` | 统一入口（前端 + API 代理 + AList 下载代理） |
| **AList** | `5244` | 文件管理界面（必须从浏览器可达） |
| **后端 API** | `8090` | 可选，Nginx 已代理 `/v2/` |
| **MySQL** | 3306 | 仅 Docker 内部，不暴露 |
| **前端** | 3000 | 仅 Docker 内部，Nginx 已代理 `/` |

### Nginx 路由规则

| 路径 | 目标 | 说明 |
|------|------|------|
| `/` | `web:3000` | 前端 SPA |
| `/v2/` | `server:8090` | 后端 API |
| `/d/` | `alist:5244/d/` | AList 文件下载（视频流） |
| `/api/fs/` | `alist:5244/api/fs/` | AList API |
| `/alist/` | `alist:5244/` | AList 管理界面 |

---

## 🚀 快速开始

### 前置要求

- Docker 20.10+ 和 Docker Compose V2
- 至少 2GB 可用磁盘空间（不含视频文件）
- 番剧视频文件

### 1. 克隆项目

```bash
git clone https://gitee.com/longdaiquan/LavaAnimeLib.git
cd LavaAnimeLib
```

### 2. 配置环境变量

```bash
cp .env.example .env
```

编辑 `.env` 文件：

```env
# 数据库密码（建议修改默认值）
MYSQL_ROOT_PASSWORD=你的Root密码
MYSQL_PASSWORD=你的数据库密码

# Nginx 对外端口
NGINX_PORT=8580

# 视频文件目录（绝对路径或相对路径）
MEDIA_PATH=./media

# 注意：SERVER_BASE_URL 留空即可
# Nginx 会代理所有请求，前端 apiBaseUrl 已设为 ""
SERVER_BASE_URL=
```

### 3. 配置后端

编辑 `server/common/config.js`，重点关注 **AList 存储节点**：

```javascript
drive: {
  list: [
    {
      id: "local",
      name: "本地存储",
      type: "alist",
      // ⚠️ 必须填 NAS 局域网 IP，不能用 Docker 内部主机名
      host: "http://192.168.x.x:5244",
      // AList 中的番剧目录路径
      path: "/LavaAnimeLib/LavaAnimeLib",
    },
  ],
},
```

### 4. 准备番剧文件

将视频文件按以下结构放入 `media/LavaAnimeLib/`：

```
media/LavaAnimeLib/
├── 2023/
│   └── TV/
│       └── 葬送的芙莉莲 400602/
│           ├── [字幕组] 葬送的芙莉莲 - 01 [1080P].mp4
│           ├── [字幕组] 葬送的芙莉莲 - 02 [1080P].mp4
│           └── ...
├── 2024/
│   ├── TV/
│   │   └── .../
│   └── 剧场版/
│       └── .../
└── 2025/
    └── ...
```

**目录命名规则**：`年份/类型(TV|剧场版|OVA)/番剧名 BangumiID/`

> 💡 Bangumi ID 获取方式：在 [bgm.tv](https://bgm.tv/) 搜索番剧，URL 中的数字即为 ID。
> 例如 `https://bgm.tv/subject/400602` → ID 为 `400602`

### 5. 构建并启动

```bash
docker compose up -d --build
```

首次构建需要 5-10 分钟（下载依赖 + 编译前端）。

### 6. 配置 AList

1. 访问 `http://你的IP:5244` 进入 AList
2. 获取管理员密码：
   ```bash
   docker exec lavalib-alist ./alist admin random
   # 或查看日志
   docker logs lavalib-alist 2>&1 | grep password
   ```
3. 登录后添加本地存储：
   - 挂载路径：`/LavaAnimeLib/LavaAnimeLib`
   - 根目录路径：`/media/LavaAnimeLib`
4. 确认能在 AList 中看到番剧目录

### 7. 同步番剧数据

```bash
docker exec lavalib-server node -e "import('./tasks/v2/main.js')"
```

此命令会：
- 从 AList 扫描番剧目录结构
- 从 Bangumi API 获取元数据和封面图
- 将数据写入 MySQL

> ⏳ 首次同步较慢，取决于番剧数量和 Bangumi API 响应速度。

### 8. 访问番剧库

- 🏠 **番剧库**：`http://你的IP:8580`
- 📁 **AList 管理**：`http://你的IP:5244`
- 🔧 **API**：`http://你的IP:8580/v2/`

### 9. 注册账号

数据库初始化时已创建默认邀请码 `LAVA2026`。注册时填入即可。

---

## ⚙️ 配置说明

### 环境变量 (.env)

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `MYSQL_ROOT_PASSWORD` | `lavaroot2026` | MySQL Root 密码 |
| `MYSQL_PASSWORD` | `lavaanime2026` | 应用数据库密码 |
| `SERVER_BASE_URL` | (空) | 后端 API 地址，留空由 Nginx 代理 |
| `NGINX_PORT` | `8080` | Nginx 对外端口 |
| `MEDIA_PATH` | `./media` | 视频文件目录 |

### 后端配置 (server/common/config.js)

此文件通过 Docker volume 以只读方式挂载，**不会被 Git 追踪**。

| 配置项 | 说明 |
|--------|------|
| `mysql` | 数据库连接信息（Docker 内用 `mysql` 作为 host） |
| `drive.list[].host` | **⚠️ AList 地址，必须用 NAS 局域网 IP**（如 `http://192.168.50.121:5244`） |
| `drive.list[].path` | AList 中的番剧目录路径 |
| `bangumi.host` | Bangumi API 地址，默认 `https://api.bgm.tv` |
| `bangumiImage.host` | 封面图 CDN，默认 `https://lain.bgm.tv/` |
| `cache` | Bangumi 数据缓存天数，默认 3 |
| `security.*` | 安全相关（Token 过期、登录限制、Referer 白名单等） |
| `mirai` / `oneBot` | QQ 通知（可选，不需要可留空） |

### 数据库初始化

`init-db/01-init.sql` 在 MySQL 容器首次启动时自动执行，创建以下表：

| 表名 | 说明 |
|------|------|
| `anime` | 番剧主表 |
| `bangumi_data` | Bangumi 元数据缓存 |
| `user` | 用户 |
| `token` | 登录 Token |
| `follow` | 追番记录 |
| `view_history` | 观看历史 |
| `invite_code` | 邀请码 |
| `settings` | 站点设置 |
| `upload_message` | 上报消息 |
| `views` | 浏览量统计 |

### 前端配置 (web/nuxt.config.ts)

`apiBaseUrl` 已设为空字符串 `""`，所有 API 请求走相对路径，由 Nginx 代理。无需修改。

---

## 📺 添加番剧

### 步骤

1. **放置文件**：将视频放入正确目录

   ```bash
   # 格式：media/LavaAnimeLib/年份/类型/番剧名 BangumiID/
   mkdir -p media/LavaAnimeLib/2024/TV/葬送的芙莉莲\ 400602/
   cp *.mp4 media/LavaAnimeLib/2024/TV/葬送的芙莉莲\ 400602/
   ```

2. **触发同步**：

   ```bash
   docker exec lavalib-server node -e "import('./tasks/v2/main.js')"
   ```

3. **验证**：访问前端查看新番剧

### 自动同步

后端内置了定时任务（`node-cron`），默认每日自动同步。也可以通过 cron 手动配置：

```bash
# 添加到 crontab，每 6 小时同步一次
0 */6 * * * docker exec lavalib-server node -e "import('./tasks/v2/main.js')"
```

---

## 🔧 日常维护

### 常用命令

```bash
# 查看日志
docker compose logs -f server      # 后端日志
docker compose logs -f web         # 前端日志
docker compose logs -f nginx       # Nginx 日志
docker compose logs -f alist       # AList 日志

# 重启服务
docker compose restart
docker compose restart server      # 只重启后端

# 重新构建（更新代码后）
docker compose up -d --build

# 进入容器调试
docker exec -it lavalib-server sh
docker exec -it lavalib-mysql mysql -ulavaanime -p

# 手动同步番剧
docker exec lavalib-server node -e "import('./tasks/v2/main.js')"

# 备份数据库
docker exec lavalib-mysql mysqldump -ulavaanime -plavaanime2026 lavaanime > backup_$(date +%Y%m%d).sql

# 恢复数据库
docker exec -i lavalib-mysql mysql -ulavaanime -plavaanime2026 lavaanime < backup.sql
```

### 创建邀请码

```bash
docker exec lavalib-mysql mysql -ulavaanime -plavaanime2026 lavaanime \
  -e "INSERT INTO invite_code (code, code_creator, expiration_time) VALUES ('NEW_CODE', NULL, NULL);"
```

### 重置 AList 密码

```bash
docker exec lavalib-alist ./alist admin random
docker logs lavalib-alist 2>&1 | grep password
```

### 更新番剧元数据

```bash
# 强制刷新所有 Bangumi 缓存
docker exec lavalib-server node -e "import('./tasks/v2/updateBangumiData.js')"
```

---

## 🐛 已知问题和修复记录

### 1. 后端 Dockerfile 必须用 `node:18-bullseye-slim`

**问题**：Prisma 5.x 需要 OpenSSL 1.1，`node:18-alpine` 和 `node:18-bookworm-slim` 都不包含。

**解决**：Dockerfile 使用 `node:18-bullseye-slim`（Debian 11，自带 OpenSSL 1.1）。

### 2. MySQL 字符集必须设为 `utf8mb4`

**问题**：使用默认 `utf8` 或 `latin1` 会导致中文（CJK）字符双重编码，出现乱码。

**解决**：`server/common/config.js` 中 `mysql.charset` 设为 `"utf8mb4"`，`01-init.sql` 中所有表也指定了 `utf8mb4_unicode_ci`。

### 3. 前端 `apiBaseUrl` 必须为空

**问题**：原项目前端 `apiBaseUrl` 指向原作者服务器，自部署需改为相对路径。

**解决**：`web/nuxt.config.ts` 中 `apiBaseUrl` 设为 `""`（空字符串），Nginx 统一代理。

### 4. 封面图 URL 去除 `/poster` 后缀

**问题**：原作者使用自定义 CDN，封面 URL 末尾带 `/poster` 后缀，自部署无此 CDN。

**解决**：`server/controllers/v2/parser/animeParser.js` 中移除了 `/poster` 后缀处理。

### 5. AList host 必须用 NAS 局域网 IP

**问题**：后端生成的视频 URL 需要浏览器直接访问，用 Docker 内部主机名 `alist` 浏览器无法解析。

**解决**：`server/common/config.js` 中 `drive.list[].host` 设为 NAS 的局域网 IP（如 `http://192.168.50.121:5244`）。

### 6. 首页推荐番剧 ID 需要清空

**问题**：原项目首页 Collection 组件中硬编码了原作者的番剧 ID。

**解决**：`web/components/Home/Collection/index.vue` 中的 `anime: [1]` 为通用 ID，按需修改。

### 7. 前端使用国内镜像加速

**问题**：国内构建前端时 npm/pnpm 下载依赖很慢。

**解决**：前端 Dockerfile 中配置了 `registry.npmmirror.com` 镜像。

### 8. Nginx 添加 AList 代理

**问题**：浏览器直接访问 AList 可能遇到跨域或端口问题。

**解决**：Nginx 配置了 `/d/`（文件下载）、`/api/fs/`（AList API）、`/alist/`（管理界面）三个代理。

---

## 📁 项目结构

```
LavaAnimeLib/
├── docker-compose.yml          # Docker Compose 主配置（5 个服务）
├── .env.example                # 环境变量模板
├── .env                        # 环境变量（含密码，不入 Git）
├── README.md                   # 本文件
├── .gitignore
│
├── nginx/
│   └── nginx.conf              # Nginx 反向代理配置
│
├── init-db/
│   └── 01-init.sql             # MySQL 初始化脚本（建表 + 默认数据）
│
├── server/                     # 后端 (Express + Prisma + MySQL)
│   ├── Dockerfile              # 后端镜像构建
│   ├── main.js                 # 入口
│   ├── package.json
│   ├── prisma/
│   │   └── schema.prisma       # Prisma 数据模型
│   ├── common/
│   │   ├── config.js           # ⚠️ 后端配置（含密码，不入 Git）
│   │   ├── config.default.js   # 配置模板
│   │   ├── configTemplate.js   # 原始模板参考
│   │   ├── api.js              # API 工具
│   │   ├── sql.js              # MySQL 连接
│   │   └── cache.js            # 缓存
│   ├── controllers/v2/         # API 控制器
│   │   ├── parser/             # 数据解析
│   │   ├── anime/              # 番剧相关
│   │   ├── user/               # 用户相关
│   │   ├── search/             # 搜索
│   │   ├── admin/              # 管理员
│   │   ├── drive/              # 存储驱动
│   │   ├── report/             # 上报处理
│   │   └── ...
│   └── tasks/v2/               # 定时任务
│       ├── main.js             # 同步入口
│       ├── bangumiAPI.js       # Bangumi API 调用
│       ├── bangumiDB.js        # Bangumi 数据库操作
│       └── tools/              # 工具函数
│
├── web/                        # 前端 (Nuxt 3 + Vue 3 + Naive UI)
│   ├── Dockerfile              # 前端多阶段构建
│   ├── nuxt.config.ts          # Nuxt 配置
│   ├── package.json
│   ├── .npmrc                  # npm 镜像配置
│   ├── components/             # Vue 组件
│   ├── composables/            # 组合式函数
│   ├── layouts/                # 布局
│   ├── pages/                  # 页面
│   ├── public/                 # 静态资源
│   └── assets/                 # 样式等
│
└── media/                      # 视频文件目录（不入 Git）
    └── LavaAnimeLib/
        └── 年份/类型/番剧名 BangumiID/
```

---

## 🙏 致谢

- **[MomijiNyan (紅葉喵)](https://github.com/MomijiNyan)** — 原项目作者
  - [LavaAnimeLibServerV2](https://github.com/MomijiNyan/LavaAnimeLibServerV2) — 后端
  - [LavaAnimeLibWeb](https://github.com/MomijiNyan/LavaAnimeLibWeb) — 前端
- **[Bangumi 番组计划](https://bgm.tv/)** — 番剧元数据和封面图 API
- **[AList](https://alist.nn.ci/)** — 文件管理器
- **[Nuxt](https://nuxt.com/) / [Vue](https://vuejs.org/) / [Naive UI](https://www.naiveui.com/)** — 前端框架
- **[Express](https://expressjs.com/) / [Prisma](https://www.prisma.io/)** — 后端框架

---

## 📄 License

前端和后端代码遵循原项目各自的开源协议。
部署配置文件（Docker Compose、Dockerfile、Nginx 配置、数据库初始化等）为 MIT 协议。
