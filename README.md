# LFS amd64 builder

从 LFS 12.4 SysV 官方 XML 生成 jhalfs Makefile，在 Ubuntu amd64 的两个独立作业中编译交叉工具链、临时工具及最终用户空间。

PR 或手动运行 Baseline。第一阶段保留 /mnt/lfs 的权限、符号链接、构建标记及源码。第二阶段在同一路径恢复并进入 chroot，执行最终系统编译，再检查 libc、gcc 和发行标识。运行失败时优先查看日志最后一个软件包；同一工作流可重跑失败作业并使用仍在保留期的第一阶段工件。全量上游测试套件当前关闭。

本地在可丢弃的 Ubuntu 24.04 amd64 虚拟机中按 workflow 的顺序操作。jhalfs 需要非 root 用户、免密 sudo、GNU 用户空间及 bash 作为 /bin/sh。请勿在日常主机执行。运行 ./test.sh 检查源清单，然后 ./configure.sh 生成构建入口。GitHub 工件 lfs-amd64 包含 zstd 压缩 tar 和 SHA256SUMS。书籍、jhalfs、源码的版本由脚本和清单锁定。书籍提供的 MD5 用作传输校验。

## 上游

[LFS 12.4](https://www.linuxfromscratch.org/lfs/view/12.4/) 提供软件包清单、勘误及书籍许可证。[ALFS](https://www.linuxfromscratch.org/alfs/) 生成 Makefile，保留上游 MIT / ISC 通知。各源包及生成系统里的软件沿用各自许可证。仓库的 MIT 许可覆盖本项目原创胶水代码。
