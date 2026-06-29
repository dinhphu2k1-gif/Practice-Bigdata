# Contributing to Practice BigData

Thank you for your interest in contributing to this project! To keep this repository premium, easy to understand, and immediately executable, we enforce strict **Technical Writer** standards. Bad documentation is a product bug—we treat poor documentation exactly like software defects.

## 🚨 Mandatory Standards

Before creating a Pull Request to add a new lab, ensure you adhere to the following rules:

### 1. 100% Working Code
- Every `docker-compose.yml`, Python script, SQL file, etc., **must** be thoroughly tested in a clean environment before committing.
- If there is a bash/shell command in the `README.md`, users must be able to copy/paste and run it successfully. Do not make assumptions about the user's environment.

### 2. No Assumption of Context
- Each lab must operate independently or clearly link to the required prerequisites.
- Explicitly declare the required tools: Docker versions, Python versions, minimum RAM, etc.

### 3. The "5-Second Test" for READMEs
Any `README.md` for a new lab must answer these 3 questions within the first 5 seconds:
1. What does this lab do? (What is this?)
2. Why should I care? What real-world problem does it solve? (Why should I care?)
3. What is the fastest way to start? (How do I start?)

### 4. Standard Documentation Structure
Do not cram theory, installation, and explanations into a single block of text.
Use the following structure for each lab's `README.md`:

- **Title & Purpose**: Concise, 1 sentence.
- **Why This Exists**: What are the real-world pain points? Why does this configuration solve them?
- **Architecture**: Data flow description (text-diagrams or embedded images are highly encouraged).
- **Prerequisites**: System installation requirements.
- **Quick Start**: The shortest path to spinning up the system (e.g., `docker-compose up -d`).
- **Step-by-Step Tutorial**: Step-by-step configuration. The more detailed the commands, the better.
- **Verification**: How to verify that the system is running correctly.
- **Clean up**: Teardown commands to prevent resource leaks.

## 📝 Pull Request Process

1. Fork this repository.
2. Create a new branch (`git checkout -b feature/new-lab-name`).
3. Create a separate directory for your lab at the root level (e.g., `/spark-streaming`).
4. Add all source code, configurations, and MOST IMPORTANTLY, a `README.md` that complies with the rules above.
5. Double-check for typos and tone (use second-person "you", present tense, and active voice).
6. Commit, push, and create a PR. Do not forget to clearly describe what your PR does.

## 💡 Writing Style Advice

- **Lead with outcomes**: Instead of saying *"This article is about Kafka"*, write *"After completing this lab, you will have a fault-tolerant Kafka cluster running"*.
- **Be specific about errors**: Instead of writing "Fix errors if any," write: *"If you encounter an `Error: ENOENT`, check that you are in the correct directory"*.
- **Cut ruthlessly**: If a sentence does not help the reader do something or understand something important, delete it. Optimize for clarity, not eloquence.

Thank you for helping build a practical Data Engineering community!
