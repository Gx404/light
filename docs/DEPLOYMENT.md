# 在自己的服务器上部署 Light

Light 的网页都在 `dist/` 中。可以让 Docker 自带的 Nginx 提供页面，也可以直接上传到现有网站。两种方式都不需要登录 GitHub、创建仓库或安装数据库。

| 服务器环境 | 推荐方式 | 配置文件 |
| --- | --- | --- |
| 已安装 Docker，想马上看到页面 | [一条命令启动](#docker) | `light-config/site.config.js` |
| 已安装 Docker Compose，需要长期维护 | [用 Compose 管理](#compose) | `light-config/site.config.js` |
| 已有网站面板、Nginx 或其他静态服务器 | [上传静态文件](#static) | 网站根目录的 `site.config.js` |

选一种方式即可。同一台服务器上的两个站点需要使用不同的端口或域名。

<a id="docker"></a>
## Docker 快速启动

连接到 Linux 服务器，进入一个准备长期保留的目录。确认 Docker 正在运行，且 8080 端口没有被占用。

```sh
docker run -d --pull=always --name light --restart unless-stopped -p 8080:80 -v "$PWD/light-config:/config" ghcr.io/gx404/light:latest
```

打开 `http://服务器IP:8080/`。首次启动时，Docker 会挂载当前目录下的 `light-config/`，Light 会把默认配置写入其中。以后重建容器时，已有配置会保留。

- 要改成 9000 端口，将 `-p 8080:80` 换成 `-p 9000:80`。
- 已有同机反向代理时，建议使用 `-p 127.0.0.1:8080:80`，仅允许本机直接连接。详见 [Docker 端口发布说明](https://docs.docker.com/engine/network/port-publishing/)。
- 如果要从另一台机器访问 8080，检查服务器的入站规则是否允许目标访客连接该端口。

在服务器上执行以下命令，健康检查应返回 `ok`。

```sh
docker ps --filter name=light
curl -fsS http://127.0.0.1:8080/healthz
```

<a id="compose"></a>
## 用 Compose 管理

以下命令在一个新目录中下载[独立的 Compose 文件](../docker-compose.ghcr.yml)。只需这一个文件，Compose 会拉取镜像并创建配置目录。

```sh
mkdir light && cd light
curl -fsSL https://raw.githubusercontent.com/Gx404/light/main/docker-compose.ghcr.yml -o compose.yaml
docker compose up -d
docker compose ps
```

Compose 默认监听 `127.0.0.1:8080`，适合由同机代理提供 HTTPS。如果要直接用服务器 IP 访问，可在 `compose.yaml` 同级新建 `.env`，写入以下内容，再运行 `docker compose up -d`。

```dotenv
BIND_ADDRESS=0.0.0.0
PORT=8080
```

使用服务器面板的 Compose 功能时，把上述 Compose 文件的内容粘贴到新项目中。请确认面板里 `./light-config` 对应的真实目录，以便日后编辑和备份。

<a id="static"></a>
## 上传静态文件

1. [下载模板 ZIP](https://github.com/Gx404/light/archive/refs/heads/main.zip) 并解压。在面板中新建静态网站，选择一个空的网站根目录。
2. 把 `dist/` **里面的内容**上传到根目录，保留 `vendor/`。上传完成后，根目录应直接包含 `index.html` 和 `site.config.js`。
3. 设置默认首页为 `index.html`，编辑 `site.config.js` 后打开网站地址。静态部署直接访问首页即可，`/healthz` 由容器提供。

如果服务器能拉取 Nginx 基础镜像，但无法拉取预构建镜像，也可以在解压后的源码根目录执行 `docker compose up -d --build`。这个方式使用 [源码构建文件](../docker-compose.yml)，默认监听 `127.0.0.1:8080`。修改 `dist/` 后需要重新构建。

## 自定义主页

Docker 用户编辑服务器上的 `light-config/site.config.js`，静态部署用户编辑网站根目录的同名文件。如果 Docker 生成的配置归 root 所有，可以使用 `sudoedit light-config/site.config.js` 编辑。下面的完整示例可以直接替换原文件，保存前记得换成自己的名称和网址。

```js
window.LIGHT_SITE = Object.freeze({
  name: 'Mori',
  title: 'Mori · 个人主页',
  tagline: 'Notes and projects.',
  intro: '这里收录我的作品和随笔。',
  description: 'Mori 的作品、文章和联系方式。',
  siteUrl: '',
  icp: null,
  links: [
    { name: '作品', url: 'https://example.com/work', icon: 'grid' },
    { name: '随笔', url: 'https://example.com/blog', icon: 'book' },
    { name: '关于', url: 'https://example.com/about', icon: 'user' },
    { name: '联系', url: 'https://example.com/contact', icon: 'mail' },
  ],
});
```

- 导航按 `links` 的顺序显示。网址要包含 `https://` 或 `http://`，图标可选 `grid`、`book`、`user`、`mail`。
- 绑定域名后，可把 `siteUrl` 改为完整的主页地址。需要显示备案信息时，把 `icp: null` 替换为 `icp: { label: '你的备案号', url: 'https://beian.miit.gov.cn/' }`。
- 配置是公开的 JavaScript 文件。只放访客可以看到的内容，保存后刷新页面即可。换图标时，将 `favicon.svg` 放在配置旁边。

### 无脚本访问与分享预览

不执行 JavaScript 的浏览器和部分分享抓取器会直接读取 HTML。要让它们也看到自定义标题、摘要和导航，请同步修改 HTML 中的 `<title>`、描述、`og:*` 标签和正文。

静态部署直接编辑根目录的 `index.html`。Docker 用户可以在首次部署的目录运行以下命令，取得一份可编辑的首页。已有同名文件时跳过这一步。

```sh
test -e light-config/index.html || curl -fsS http://127.0.0.1:8080/ -o light-config/index.html
```

容器只从挂载目录读取 `site.config.js`、`favicon.svg` 和 `index.html`。自定义的首页会优先于镜像里的首页，升级后需要自行合并 HTML 变更。将自定义的 `index.html` 移出该目录即可恢复镜像的首页。

## 绑定域名和 HTTPS

将域名解析到服务器，确认代理可以接收来自访客的 HTTP 和 HTTPS 请求。下面假设代理运行在宿主机，Light 监听 `127.0.0.1:8080`。

- **服务器面板或 Nginx**　给域名添加反向代理，目标填写 `http://127.0.0.1:8080`，在面板或 Nginx 中为域名配置证书。
- **Caddy**　参考[单站点配置](../deploy/Caddyfile)，把 `example.com` 换成自己的域名，合并到已有配置后重新加载。

```caddyfile
example.com {
    encode zstd gzip
    reverse_proxy 127.0.0.1:8080
}
```

如果代理也在容器中，可以让两个容器加入同一个 Docker 网络，通过 Light 的容器名和内部端口 80 访问，例如 `http://light:80`。此时代理容器内的 `127.0.0.1` 指向代理自身。

## 更新和回退

更新前备份 `light-config/`，保留使用中的端口、挂载目录和镜像版本。静态站点请备份网站根目录，在新版本中合并自己的配置、图标和首页后再替换。

### 使用 Docker 命令启动的站点

先回到首次启动的目录，确认 `light-config/site.config.js` 是当前站点的配置。按顺序执行，任何一步失败都应先检查原因。以下示例沿用快速启动的端口，使用代理时请保留原有绑定地址。

```sh
docker pull ghcr.io/gx404/light:latest
docker rename light light-previous
docker stop light-previous
docker run -d --name light --restart unless-stopped -p 8080:80 -v "$PWD/light-config:/config" ghcr.io/gx404/light:latest
curl -fsS --retry 5 --retry-connrefused http://127.0.0.1:8080/healthz
```

确认首页和导航正常后，用 `docker rm light-previous` 清理已经停止的旧容器。若新版本异常且旧容器还在，先移除这次新建的容器，再恢复原来的容器。

```sh
docker rm -f light
docker rename light-previous light
docker start light
```

### 使用 Compose 的站点

在 `compose.yaml` 所在目录执行以下命令。第一条输出当前镜像的完整摘要，请记下它以便回退。

```sh
docker image inspect "$(docker compose images -q home)" --format '{{index .RepoDigests 0}}'
docker compose pull
docker compose up -d
docker compose ps
```

要回退，在 `.env` 中加入 `LIGHT_IMAGE=` 并在等号后粘贴保存的完整镜像地址及摘要，再运行 `docker compose up -d`。恢复跟随最新版时，移除这行，重新拉取和启动。

## 常见问题

| 现象 | 先检查 |
| --- | --- |
| 浏览器连不上 | 在服务器请求 `/healthz`。本机正常时，核对端口绑定、入站规则和代理目标。 |
| 容器无法启动 | 用 `docker logs --tail 50 light` 或 `docker compose logs --tail 50 home` 查看日志，检查端口是否占用、首次启动时挂载目录是否可写。 |
| 修改后仍显示 Light | 打开站点的 `/site.config.js`，确认返回的是刚保存的内容。若文件正确，检查引号和逗号，并确认页面没有被代理缓存。 |
| 首页有文字却没有流体效果 | 检查系统的减少动态效果设置、浏览器的 WebGL 支持，以及静态部署是否上传了 `vendor/fluid.js`。 |
