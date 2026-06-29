#!/bin/bash
set -e

# Khởi chạy Service Manager nếu đã có, nếu chưa thì in ra thông báo cho user
export OGG_VAR_HOME=/u01/app/ogg/deployments/srvmgr/var
export OGG_ETC_HOME=/u01/app/ogg/deployments/srvmgr/etc

if [ ! -d "/u01/app/ogg/deployments/srvmgr" ]; then
    echo "======================================================================"
    echo "GoldenGate Software đã được cài đặt thành công tại /u01/app/ogg/"
    echo "Tuy nhiên, Service Manager chưa được cấu hình (chưa chạy oggca.sh)."
    echo ""
    echo "Đang tự động khởi tạo Service Manager và Deployment bằng lệnh oggca.sh..."
    echo "Lưu ý: Quá trình này có thể tốn vài phút."
    echo "======================================================================"

    echo "Khởi tạo Service Manager và PG Deployment..."
    export ODBCINST=/u01/app/ogg/pg/datadirect/odbcinst.ini
    export OGG_HOME=/u01/app/ogg/pg
    /u01/app/ogg/pg/bin/oggca.sh -silent \
        CONFIGURATION_OPTION=ADD \
        DEPLOYMENT_NAME=pg \
        ADMINISTRATOR_USER=ggadmin \
        ADMINISTRATOR_PASSWORD=${OGG_ADMIN_PWD:-Welcome2OGG123} \
        SERVICEMANAGER_DEPLOYMENT_HOME=/u01/app/ogg/deployments/srvmgr \
        HOST_SERVICEMANAGER=0.0.0.0 \
        PORT_SERVICEMANAGER=9001 \
        SECURITY_ENABLED=false \
        STRONG_PWD_POLICY_ENABLED=false \
        CREATE_NEW_SERVICEMANAGER=true \
        REGISTER_SERVICEMANAGER_AS_A_SERVICE=false \
        INTEGRATE_SERVICEMANAGER_WITH_XAG=false \
        EXISTING_SERVICEMANAGER_IS_XAG_ENABLED=false \
        OGG_SOFTWARE_HOME=/u01/app/ogg/pg \
        OGG_DEPLOYMENT_HOME=/u01/app/ogg/deployments/pg \
        ADMINISTRATION_SERVER_ENABLED=true \
        PORT_ADMINSRVR=9002 \
        DISTRIBUTION_SERVER_ENABLED=true \
        PORT_DISTSRVR=9003 \
        RECEIVER_SERVER_ENABLED=true \
        PORT_RCVRSRVR=9004 \
        METRICS_SERVER_ENABLED=true \
        PORT_PMSRVR=9005 \
        PMSRVR_DATASTORE_TYPE=BDB \
        ENV_POSTGRESQL_ODBCINST=/u01/app/ogg/pg/datadirect/odbcinst.ini \
        POSTGRESQL_ODBCINST=/u01/app/ogg/pg/datadirect/odbcinst.ini \
        OGG_SCHEMA=ggadmin || echo "WARNING: Lỗi khi add PG deployment."

    echo "Khởi tạo Deployment cho BigData..."
    export OGG_HOME=/u01/app/ogg/bd
    /u01/app/ogg/bd/bin/oggca.sh -silent \
        CONFIGURATION_OPTION=ADD \
        DEPLOYMENT_NAME=bd \
        ADMINISTRATOR_USER=ggadmin \
        ADMINISTRATOR_PASSWORD=${OGG_ADMIN_PWD:-Welcome2OGG123} \
        SERVICEMANAGER_DEPLOYMENT_HOME=/u01/app/ogg/deployments/srvmgr \
        HOST_SERVICEMANAGER=0.0.0.0 \
        PORT_SERVICEMANAGER=9001 \
        SECURITY_ENABLED=false \
        STRONG_PWD_POLICY_ENABLED=false \
        CREATE_NEW_SERVICEMANAGER=false \
        REGISTER_SERVICEMANAGER_AS_A_SERVICE=false \
        INTEGRATE_SERVICEMANAGER_WITH_XAG=false \
        EXISTING_SERVICEMANAGER_IS_XAG_ENABLED=false \
        OGG_SOFTWARE_HOME=/u01/app/ogg/bd \
        OGG_DEPLOYMENT_HOME=/u01/app/ogg/deployments/bd \
        ADMINISTRATION_SERVER_ENABLED=true \
        PORT_ADMINSRVR=9006 \
        DISTRIBUTION_SERVER_ENABLED=true \
        PORT_DISTSRVR=9007 \
        RECEIVER_SERVER_ENABLED=true \
        PORT_RCVRSRVR=9008 \
        METRICS_SERVER_ENABLED=true \
        PORT_PMSRVR=9009 \
        PMSRVR_DATASTORE_TYPE=BDB || echo "WARNING: Lỗi khi add BD deployment."
fi

# Chạy Service Manager ở foreground để giữ container sống
echo "Đang khởi chạy Service Manager..."
export OGG_HOME=/u01/app/ogg/pg
if [ -f "${OGG_HOME}/bin/ServiceManager" ]; then
    exec ${OGG_HOME}/bin/ServiceManager
else
    echo "ERROR: Không tìm thấy ServiceManager. Container sẽ sleep vô tận để bạn có thể vào debug (docker exec -it cdc_goldengate bash)."
    exec tail -f /dev/null
fi

