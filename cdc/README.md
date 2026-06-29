# 🔄 Change Data Capture: PostgreSQL to Kafka

> Build a real-time data pipeline from a Core Banking system (PostgreSQL) to Kafka using Oracle GoldenGate Microservices.

[![Docker Compose](https://img.shields.io/badge/docker--compose-ready-blue.svg)](https://docs.docker.com/compose/)
[![Oracle GoldenGate](https://img.shields.io/badge/Oracle_GoldenGate-26ai-red.svg)](https://www.oracle.com/integration/goldengate/)
[![Kafka](https://img.shields.io/badge/Apache_Kafka-7.4-black.svg)](https://kafka.apache.org/)

## 🌟 Why CDC?

In major banking or transactional systems, data is often copied in batches (batch processing) nightly to a Data Warehouse, causing a T+1 day latency. When business requirements demand instant fraud detection or real-time executive reports, this latency is unacceptable.

**Change Data Capture (CDC)** solves this problem. Instead of using `SELECT` queries, CDC reads directly from the database's Write-Ahead Log (WAL). This approach extracts data changes almost instantly (< 10 seconds) **without slowing down** the source system (OLTP).

## 🏗️ Architecture

```mermaid
flowchart TD
    subgraph PG[PostgreSQL Database]
        direction LR
        TBL[(TBL_TRANSACTIONS)] -- write --> WAL[WAL]
        WAL -- decode --> SLOT[Replication Slot]
    end

    subgraph OGG[Oracle GoldenGate]
        direction TB
        EXT[Extract]
        TRL[(Trail File)]
        REP[Replicat]
        
        EXT -->|Write binary buffer| TRL
        TRL --> REP
    end

    subgraph KAFKA[Apache Kafka / Schema Reg.]
        direction TB
        BROKER[(Message Broker)]
    end

    SLOT -- "Read WAL (pgoutput)" --> EXT
    REP -- "Push JSON/Avro" --> BROKER
```

This lab uses Docker Compose to spin up the entire environment above, allowing you to experience a real-world data flow firsthand.

## 📋 Prerequisites

- **Docker** and **Docker Compose** (v2.x).
- **Python 3.9+** (and the `psycopg2-binary` library) to run the sample transaction generation script.
- At least **8GB of free RAM** for Docker (Oracle GoldenGate and the Kafka Cluster require significant memory).

## 🚀 Quick Start

The fastest steps to get data flowing from PostgreSQL to Kafka.

### 1. Start the Infrastructure

Navigate to the `cdc` directory and run docker-compose:

```bash
docker-compose up -d
```

This process will take a few minutes the first time, as Docker needs to build the `Oracle GoldenGate` image (automatically installed via response files in the `ogg-custom` directory). Check the status with the `docker-compose ps` command. Ensure all containers are in the `Up` state.

### 2. Generate Transactions

Install the PostgreSQL connection driver for Python:
```bash
pip install psycopg2-binary
```

Run the random data generation script (this will run continuously):
```bash
python generate_transactions.py
```
> **Tip**: Leave this terminal window open and running. The script will continuously push data (`INSERT` commands) into the `tbl_transactions` table in PostgreSQL.

### 3. Verify Data on Kafka UI

Open your browser and access the Kafka UI at: [http://localhost:8080](http://localhost:8080)

If the CDC pipeline is set up correctly (the Extract and Replicat configurations are pre-loaded in GoldenGate), you will see:
- A newly, automatically created Topic named: `bankdb.core.tbl_transactions`.
- In the **Messages** tab of that topic, transactions will continuously appear in real-time with a clearly defined format (serialized by the Schema Registry).

## 🛠️ Step-by-Step Tutorial

*Detailed look at the background configurations.*

### Step 1: Enable Logical Decoding on PostgreSQL

In the `docker-compose.yml` file, the `postgres` service has the following configuration:
```yaml
    command: 
      - "postgres"
      - "-c"
      - "wal_level=logical"
      - "-c"
      - "max_replication_slots=5"
      - "-c"
      - "max_wal_senders=5"
```
The `wal_level=logical` configuration requires PostgreSQL to store sufficient event information in the WAL (Write-Ahead Log) rather than just physical disk block changes. This allows GoldenGate to read and translate them back into logical statements.

In the `init.sql` file:
```sql
ALTER TABLE core.tbl_transactions REPLICA IDENTITY FULL;
```
This command requires PostgreSQL to record the old values (before-image) of all columns whenever an `UPDATE` or `DELETE` command occurs. If you skip this step on a table without a primary key, Kafka will not receive `UPDATE`/`DELETE` information.

### Step 2: Declare Extract (Oracle GoldenGate)

The **Extract** process connects directly to PostgreSQL's `Replication Slot` via the `pgoutput` plugin.

The configuration for the Extract process (`EXT_TXN.prm`):
```text
EXTRACT EXT_TXN
USERIDALIAS ogg_pg DOMAIN OracleGoldenGate
EXTTRAIL tx
TABLE core.*;
```
It reads changes from all tables within the `core` schema, normalizes them, and writes them to local buffer files (Trail files) starting with the `tx` prefix.

### Step 3: Declare Replicat to Push to Kafka

The **Replicat** process (part of the Big Data Adapter) reads the binary Trail files and pushes the data to Kafka (acting as a Kafka Producer).

The Replicat configuration (`REP_KAF.prm`):
```text
REPLICAT rep_kaf
TARGETDB LIBFILE libggjava.so SET property=/u01/app/ogg/deployments/bd/etc/conf/ogg/rep_kaf.properties
MAP core.*, TARGET bankdb.core.*;
```

In the `rep_kaf.properties` file, the system uses the Handler Type `kafkaconnect` and points directly to the Confluent Schema Registry. Therefore, every message pushed to Kafka is serialized using the standard **Avro** format. This allows downstream systems (Consumers) like Apache Spark, Flink, or ClickHouse to easily process the data structure without fearing Schema errors.

## 🧹 Clean Up

After you finish testing:
1. Press `Ctrl + C` in the terminal running the Python script to stop data generation.
2. Remove the containers, networks, and volumes to free up RAM and disk space:

```bash
docker-compose down -v
```

> [!WARNING]
> The `-v` flag will completely wipe the data stored in the Docker Volumes for PostgreSQL and Kafka. Do not use this flag in a Production environment.
