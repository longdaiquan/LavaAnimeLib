FROM node:18-bullseye-slim

WORKDIR /app

# 安装依赖
COPY package.json package-lock.json ./
RUN npm ci

# 复制源码
COPY . .

# 生成 Prisma Client
RUN npx prisma generate

# 清理 devDependencies
RUN npm prune --production 2>/dev/null || true

EXPOSE 8090

CMD ["node", "main.js"]
