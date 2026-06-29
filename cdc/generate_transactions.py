import time
import random
import uuid
import psycopg2
from datetime import datetime

# Cấu hình kết nối PostgreSQL (dựa theo docker-compose.yml)
DB_PARAMS = {
    "dbname": "bankdb",
    "user": "admin",
    "password": "StrongAdminPass123",
    "host": "localhost",
    "port": "5432"
}

TXN_TYPES = ['TRANSFER', 'DEPOSIT', 'WITHDRAW', 'PAYMENT', 'REFUND']
STATUSES = ['COMPLETED', 'PENDING', 'FAILED', 'PROCESSING']

def generate_transaction():
    """Tạo ngẫu nhiên dữ liệu cho một giao dịch"""
    txn_id = f"TXN-{uuid.uuid4().hex[:8].upper()}"
    account_id = f"ACC{random.randint(1000, 9999)}"
    # Số tiền ngẫu nhiên từ 10,000 VND đến 5,000,000 VND
    amount = round(random.uniform(10000.0, 5000000.0), 2)
    txn_type = random.choice(TXN_TYPES)
    # Tỉ lệ Completed cao hơn (70%)
    status = random.choices(STATUSES, weights=[0.7, 0.1, 0.1, 0.1], k=1)[0]
    
    return (txn_id, account_id, amount, 'VND', txn_type, status)

def main():
    print(f"Đang kết nối tới PostgreSQL {DB_PARAMS['host']}:{DB_PARAMS['port']}...")
    try:
        # Tạo kết nối
        conn = psycopg2.connect(**DB_PARAMS)
        conn.autocommit = True # Tự động commit sau mỗi câu lệnh
        cursor = conn.cursor()
        print("Kết nối thành công! Bắt đầu chèn dữ liệu giao dịch liên tục (nhấn Ctrl+C để dừng)...\n")
        
        count = 0
        while True:
            txn = generate_transaction()
            
            insert_query = """
                INSERT INTO core.tbl_transactions (txn_id, account_id, amount, currency, txn_type, status)
                VALUES (%s, %s, %s, %s, %s, %s)
            """
            
            # Thực thi câu lệnh insert
            cursor.execute(insert_query, txn)
            count += 1
            
            # In log ra màn hình
            timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
            print(f"[{timestamp}] [#{count}] Inserted: {txn[0]} | Account: {txn[1]} | Amount: {txn[2]:,.2f} {txn[3]} | Type: {txn[4]} | Status: {txn[5]}")
            
            # Tạm dừng ngẫu nhiên từ 0.5 đến 2 giây trước khi chèn tiếp
            time.sleep(random.uniform(0.5, 2.0))
            
    except psycopg2.OperationalError as e:
        print(f"\n❌ Lỗi kết nối Database. Vui lòng kiểm tra Docker container đã chạy và expose port 5432 chưa.\nChi tiết lỗi: {e}")
    except psycopg2.Error as e:
        print(f"\n❌ Lỗi thao tác Database: {e}")
    except KeyboardInterrupt:
        print(f"\n\n🛑 Đã dừng tiến trình tạo dữ liệu. Tổng cộng đã chèn {count} giao dịch.")
    finally:
        if 'conn' in locals() and conn:
            cursor.close()
            conn.close()
            print("Đã đóng kết nối Database.")

if __name__ == "__main__":
    main()
