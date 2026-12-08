# PhysLab Android

> 把 [PhysLab](https://github.com/ddd288889-ops/physlab) 打包成可离线运行的 Android 应用。

PhysLab 是一个零依赖的 WebGL1 GGX PBR 3D 物理实验室，包含 **31 个交互式 3D 实验**、**209 个公式可视化**和完整的不确定度计算引擎。本项目用一层极简的 Android WebView 外壳，把上游官方的 **单文件离线构建**（`python3 tools/build.py --single-file`）装进 APK，安装后无需网络即可使用。

## 下载安装

前往 [Releases](../../releases) 下载 `physlab-v1.3.0.apk`，传到手机后直接安装（需要允许「安装未知来源应用」）。

- 包名：`com.physlab.app`
- 版本：1.3.0（versionCode 1）
- 最低系统：Android 7.0（API 24）
- 目标系统：Android 14（API 34）
- 体积：约 13 MB
- 签名：v2 + v3 APK Signature Scheme

## 目录结构

```
.
├── android/
│   ├── AndroidManifest.xml                 # 应用清单（全屏、硬件加速、无网络权限）
│   ├── java/com/physlab/app/MainActivity.java  # WebView 外壳
│   ├── res/                                # 名称与启动图标
│   └── assets/physlab/index.html           # 20 MB 官方单文件离线构建
├── build.sh                                # 免 Gradle 的一键构建脚本
├── physlab-v1.3.0.apk                      # 已签名 Release APK
└── LICENSE                                 # MIT（继承自上游）
```

## 从源码构建

需要 JDK 17+、Android SDK Platform 34、Build-Tools 34.0.0 与 `zip`：

```bash
ANDROID_HOME=/path/to/android-sdk ./build.sh
```

脚本会依次执行 `aapt2` 资源编译与链接、`javac` 编译、`d8` 生成 dex、打包 assets，最后用 `apksigner` 签名。默认在 `release.jks` 生成自签名密钥（可通过 `PHYSLAB_STORE_PASS` 修改口令）。

若要更新上游网页内容：

```bash
git clone https://github.com/ddd288889-ops/physlab.git
cd physlab && python3 tools/build.py --single-file
cp dist-offline/index.html /path/to/physlab-apk/android/assets/physlab/index.html
./build.sh
```

## 致谢与许可

本项目是 [ddd288889-ops/physlab](https://github.com/ddd288889-ops/physlab) 的 Android 分发封装，网页内容版权归原作者所有，遵循 [MIT License](LICENSE)。音效中包含的 CC0 录音署名见应用内「Credits & License」页面。

Android 外壳代码同样以 MIT 许可发布。
