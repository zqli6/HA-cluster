# SQL 初始化镜像
# 基础镜像内置 mysql 和 mysqladmin 客户端，版本与 PXC 集群保持一致。
FROM percona/percona-xtradb-cluster:8.0.35-27.1

# 将本目录 sql/ 下的所有独立 SQL 文件打包到镜像。
COPY sql/ /opt/init-sql/

# SQL 只需要读取权限；初始化 Job 不会修改镜像内文件。
USER root
RUN find /opt/init-sql -type f -exec chmod 0444 {} \; \
    && find /opt/init-sql -type d -exec chmod 0555 {} \;

# 保持前台等待；Kubernetes Job 会通过 command 覆盖此默认命令。
CMD ["sh", "-c", "ls -lh /opt/init-sql && sleep infinity"]
