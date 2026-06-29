# 🚀 Practice BigData

> **Enterprise-grade, hands-on Big Data projects and step-by-step guides.**

[![Tech Stack: Data Engineering](https://img.shields.io/badge/Tech_Stack-Data_Engineering-blue.svg)](https://github.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## 🌟 Why This Exists

Most Big Data courses stop at theory or basic "Hello World" examples. When entering a real-world enterprise environment, Data Engineers face complex challenges regarding infrastructure architecture, distributed systems, real-time streaming, and performance optimization.

**Practice BigData** bridges that gap. This repository consolidates **hands-on labs** that accurately simulate the architecture and operational challenges faced by major tech companies. Each lab comes with documentation held to the highest standards of accuracy and clarity.

## 🗂️ Available Labs

| Module Name | Brief Description | Core Technologies |
|---|---|---|
| [**Change Data Capture (CDC)**](./cdc) | Real-time core banking transaction synchronization from an OLTP database to a Message Broker. | PostgreSQL, Oracle GoldenGate (Microservices), Apache Kafka, Confluent Schema Registry |
| *(Coming Soon)* | *Data Lakehouse, Streaming Analytics architectures, etc.* | *Spark, ClickHouse, Airflow...* |

## 🛠️ System Requirements

To smoothly run the labs in this repository, your machine or server must meet the following specifications:

- **OS**: Linux / macOS / WSL2 (Windows)
- **Memory**: Minimum 16GB RAM (32GB recommended for multi-service labs)
- **Tools**: 
  - Docker & Docker Compose (v2.x)
  - Python 3.9+ (for running random data generation scripts)
  - Git

## 🚀 How to Use This Repo

This repository is designed as a **Mono-repo**, meaning each sub-directory is a completely independent lab (module). The resources of one lab do not affect another.

1. **Clone the entire repository:**
   ```bash
   git clone https://github.com/your-username/Practice-Bigdata.git
   cd Practice-Bigdata
   ```

2. **Pick a Lab:**
   Refer to the *Available Labs* table above to choose a topic you want to practice.

3. **Enter the isolated lab environment:**
   Each lab has its own Docker environment, scripts, and documentation. Simply `cd` into the corresponding directory. For example:
   ```bash
   cd cdc
   ```

4. **Follow the documentation:**
   Carefully read the `README.md` **located inside that lab's directory**. Just follow the Step-by-Step guide. All commands and code snippets are rigorously tested (100% testable).

## 🤝 Contributing

We always welcome high-quality new labs. To maintain the project's premium standards (clear documentation, passing the 5-second test, 100% working scripts), please carefully read [CONTRIBUTING.md](./CONTRIBUTING.md) before creating a Pull Request.

---
*Designed and maintained by passionate Data Engineers.*
