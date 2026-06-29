-- =====================================================================
-- 1. Database Replication Privileges (Theo tài liệu Oracle GoldenGate)
-- =====================================================================

-- Tạo role chuyên dụng với quyền LOGIN, REPLICATION và SUPERUSER (để chạy ADD TRANDATA)
CREATE ROLE ggadmin WITH LOGIN REPLICATION SUPERUSER PASSWORD 'StrongPassword123!';

-- Cấp quyền CONNECT vào database
GRANT CONNECT ON DATABASE bankdb TO ggadmin;

-- Tạo schema chứa dữ liệu nghiệp vụ
CREATE SCHEMA core;

-- Cấp quyền USAGE và SELECT trên schema cần replicate
GRANT USAGE ON SCHEMA core TO ggadmin;
GRANT SELECT ON ALL TABLES IN SCHEMA core TO ggadmin;
ALTER DEFAULT PRIVILEGES IN SCHEMA core GRANT SELECT ON TABLES TO ggadmin;

-- =====================================================================
-- 2. Heartbeat and Checkpoint Table Privileges
-- =====================================================================

-- Cấp quyền CREATE trên toàn bộ database để GG tự tạo cấu trúc Heartbeat
GRANT CREATE ON DATABASE bankdb TO ggadmin;

-- Hoặc tạo sẵn schema riêng (GGSCHEMA) và cấp toàn quyền trong schema đó
CREATE SCHEMA ggschema AUTHORIZATION ggadmin;
GRANT CREATE, USAGE ON SCHEMA ggschema TO ggadmin;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA ggschema TO ggadmin;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA ggschema TO ggadmin;

-- Tạo bảng transactions
CREATE TABLE core.tbl_transactions (
    txn_id VARCHAR(50) PRIMARY KEY,
    account_id VARCHAR(50) NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'VND',
    txn_type VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Bật Replica Identity Full để ghi log cả update/delete details
ALTER TABLE core.tbl_transactions REPLICA IDENTITY FULL;

-- Chèn dữ liệu mẫu
-- INSERT INTO core.tbl_transactions (txn_id, account_id, amount, txn_type, status)
-- VALUES 
-- ('TXN001', 'ACC1001', 500000.00, 'TRANSFER', 'COMPLETED'),
-- ('TXN002', 'ACC1002', 1200000.00, 'DEPOSIT', 'COMPLETED'),
-- ('TXN003', 'ACC1003', 50000.00, 'WITHDRAW', 'PENDING');
