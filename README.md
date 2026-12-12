# Light

把名字、一句介绍和常用链接放在同一页。Light 是一个可以在自己服务器上运行的静态个人主页模板。点击或拖动背景，颜色会随手势流动。手机上导航自动排成两列，浏览器关闭动态效果或不支持 WebGL 时会显示静态背景。

## 一条命令部署到自己的服务器

在装有 Docker 的 Linux 服务器上，进入你准备长期存放配置的目录，执行下面这条命令。镜像支持 AMD64 和 ARM64，无需 GitHub 账号、Git、Node.js 或数据库。

```sh
docker run -d --pull=always --name light --restart unless-stopped -p 8080:80 -v "$PWD/light-config:/config" ghcr.io/gx404/light:latest
```

在浏览器打开 **`http://服务器IP:8080/`**。这条命令对外开放 HTTP 端口 8080。若由同一台服务器上的 Nginx 或 Caddy 代理，请把 `-p 8080:80` 换成 `-p 127.0.0.1:8080:80`。

## 把主页改成自己的

首次启动会在当前目录生成 **`light-config/site.config.js`**。打开它，替换默认文案和示例链接，保存后刷新网页即可。站点配置留在服务器上，换镜像时挂载同一目录就能继续使用。

| 想改什么 | 改哪里 |
| --- | --- |
| 页面大字、页脚名称和浏览器标签 | `name`、`title` |
| 标语、介绍和分享摘要 | `tagline`、`intro`、`description` |
| 导航按钮 | `links` 中的名称、完整网址和图标 |
| 正式网址、备案信息 | 按需填写 `siteUrl`、`icp`，默认留空或隐藏 |
| 浏览器图标 | 把自己的 `favicon.svg` 放进 `light-config/` |

默认链接都指向 `example.com`。配置会发送到访客的浏览器，请只填写可以公开的内容。

## 其他部署方式

- **服务器面板或静态站点**　[下载源码压缩包](https://github.com/Gx404/light/archive/refs/heads/main.zip)，将 [`dist/`](dist/) 里的全部文件和目录上传到网站根目录。无需构建。
- **Docker Compose**　下载[独立配置文件](https://raw.githubusercontent.com/Gx404/light/main/docker-compose.ghcr.yml)，按[服务器部署指南](docs/DEPLOYMENT.md)启动、绑定域名、更新或回退。
- **本地预览**　在源码根目录执行 `node preview.mjs`，打开 [本机预览页](http://127.0.0.1:4173/)。预览和静态部署使用 [`dist/site.config.js`](dist/site.config.js)。

[配置示例与常见问题](docs/DEPLOYMENT.md) · [流体引擎来源和许可](THIRD_PARTY.md)
