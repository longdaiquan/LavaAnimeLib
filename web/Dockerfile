FROM node:18-alpine AS builder

WORKDIR /app

# 安装 pnpm + 使用国内镜像加速
RUN npm install -g pnpm

# 安装依赖（使用镜像加速）
COPY package.json pnpm-lock.yaml .npmrc ./
RUN pnpm config set registry https://registry.npmmirror.com && pnpm install --frozen-lockfile

# 复制源码
COPY . .

# 构建参数：后端 API 地址
ARG SERVER_BASE_URL=http://localhost:8090
ENV SERVER_BASE_URL=${SERVER_BASE_URL}

# 构建
RUN pnpm generate

# ===== 生产镜像 =====
FROM nginx:alpine

# 复制构建产物
COPY --from=builder /app/.output/public /usr/share/nginx/html

# Nginx SPA 配置
RUN echo 'server { \
    listen 3000; \
    root /usr/share/nginx/html; \
    index index.html; \
    location / { \
        try_files $uri $uri/ /index.html; \
    } \
}' > /etc/nginx/conf.d/default.conf

EXPOSE 3000

CMD ["nginx", "-g", "daemon off;"]
