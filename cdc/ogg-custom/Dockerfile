FROM oraclelinux:8

# Install dependencies
RUN dnf update -y && \
    dnf install -y java-11-openjdk unzip tar libaio net-tools hostname iputils sudo wget libnsl && \
    dnf clean all

# Add oracle user
RUN groupadd -g 54321 oinstall && \
    groupadd -g 54322 dba && \
    groupadd -g 54323 oracle && \
    useradd -u 54321 -g oinstall -G dba,oracle -m oracle && \
    echo "oracle ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers

# Create directories
RUN mkdir -p /u01/app/ogg/pg && \
    mkdir -p /u01/app/ogg/bd && \
    mkdir -p /u01/app/oraInventory && \
    mkdir -p /u01/app/ogg/deployments && \
    mkdir -p /home/oracle/install && \
    chown -R oracle:oinstall /u01 && \
    chown -R oracle:oinstall /home/oracle/install

USER oracle
WORKDIR /home/oracle/install

# Copy response files and install binaries
COPY ogg-custom/oggcore_pg.rsp /home/oracle/install/
COPY ogg-custom/oggcore_bd.rsp /home/oracle/install/
COPY Oracle_GoldenGate_Postgres.zip /home/oracle/install/
COPY Oracle_GoldenGate_BigData.zip /home/oracle/install/

# Install GoldenGate for PostgreSQL
RUN unzip Oracle_GoldenGate_Postgres.zip -d pg_install && \
    cd pg_install/ggs_Linux_x64_PostgreSQL_services_shiphome/Disk1 && \
    ./runInstaller -silent -waitForCompletion -ignoreSysPrereqs -responseFile /home/oracle/install/oggcore_pg.rsp || (cat /u01/app/oraInventory/logs/installActions*.log && exit 1) && \
    cd /home/oracle/install && rm -rf pg_install Oracle_GoldenGate_Postgres.zip

# Install GoldenGate for BigData
RUN unzip Oracle_GoldenGate_BigData.zip -d bd_install && \
    cd bd_install/ggs_Linux_x64_BigData_services_shiphome/Disk1 && \
    ./runInstaller -silent -waitForCompletion -ignoreSysPrereqs -responseFile /home/oracle/install/oggcore_bd.rsp || (cat /u01/app/oraInventory/logs/installActions*.log && exit 1) && \
    cd /home/oracle/install && rm -rf bd_install Oracle_GoldenGate_BigData.zip

# Download Kafka and Confluent libraries for OGG Big Data
USER root
RUN mkdir -p /opt/kafka && \
    wget -qO- https://packages.confluent.io/archive/7.4/confluent-community-7.4.0.tar.gz | tar xz -C /opt/kafka --strip-components=1 && \
    chown -R oracle:oinstall /opt/kafka
USER oracle

# Add entrypoint script
COPY --chown=oracle:oinstall ogg-custom/entrypoint.sh /home/oracle/entrypoint.sh
RUN chmod +x /home/oracle/entrypoint.sh

ENV OGG_HOME=/u01/app/ogg/pg
ENV PATH=$OGG_HOME/bin:$PATH
ENV LD_LIBRARY_PATH=$OGG_HOME/lib

EXPOSE 9001 9002 9003 9004 9005 9006 9007

ENTRYPOINT ["/home/oracle/entrypoint.sh"]
