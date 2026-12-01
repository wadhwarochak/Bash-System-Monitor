# Bash System Monitor

[![Platform](https://img.shields.io/badge/Platform-Amazon%20Linux%202023-orange)](https://aws.amazon.com/linux/amazon-linux-2023/)
[![Shell](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Cloud](https://img.shields.io/badge/Cloud-AWS%20EC2-FF9900?logo=amazonaws&logoColor=white)](https://aws.amazon.com/ec2/)
[![Version Control](https://img.shields.io/badge/Version%20Control-GitHub-181717?logo=github)](https://github.com/)
[![Status](https://img.shields.io/badge/Project-Active-success)]()

A Linux-based system monitoring and log management project developed using **Bash scripting**, running on an **AWS EC2 instance (Amazon Linux 2023)**.

The project demonstrates system resource monitoring, automated log generation, log analysis, log archiving, log cleanup, reporting and Linux administration through shell scripting.

---

## 1. Project Overview

This project is designed to automate common Linux system administration and monitoring activities using Bash scripts.

It consists of two major functional areas:

- **System Monitoring:** Collect system information and monitor CPU, memory, disk utilization and running processes.
- **Log Management:** Generate application logs, analyze log entries, archive older logs and clean up expired files.

The project is hosted on GitHub and executed on an AWS EC2 Linux environment.

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| Bash Shell | Automation and scripting |
| Amazon Linux 2023 | Linux execution environment |
| AWS EC2 | Cloud-based Linux server |
| Git & GitHub | Source code management |
| Linux Commands | System monitoring and file management |
| Cron | Scheduled task configuration |

## 3. Project Features

### A. System Monitoring

- System information collection
- CPU utilization monitoring
- Memory utilization monitoring
- Disk usage monitoring
- Running process monitoring
- Configurable warning and critical thresholds
- Timestamped monitoring reports

### B. Log Management

| Script | Functionality |
|---|---|
| `log_generator.sh` | Generates sample application logs |
| `log_analyzer.sh` | Analyzes generated logs and creates reports |
| `log_archiver.sh` | Identifies and archives eligible log files |
| `log_cleaner.sh` | Identifies expired files for cleanup |

### C. Log Archiving and Cleanup

- Configurable retention periods
- Maximum file-size configuration
- Dry-run execution mode
- Explicit execution mode using `--execute`
- Archiving and cleanup summaries
- File-level processing statistics

### D. Reporting

- System monitoring reports
- Daily log analysis reports
- Archiver execution summaries
- Cleaner execution summaries

## 4. Repository Structure

```text
Bash-System-Monitor/
│
├── application/
│
├── config/
│   └── monitoring.conf
│
├── cron/
│
├── reports/
│   ├── daily/
│   └── monitoring/
│
├── scripts/
│   ├── log_generator.sh
│   ├── log_analyzer.sh
│   ├── log_archiver.sh
│   ├── log_cleaner.sh
│   │
│   └── monitoring/
│       ├── system_info.sh
│       ├── cpu_monitor.sh
│       └── run_all_monitors.sh
│
├── tests/
│
├── zOUTPUT/
│
├── .gitignore
├── push.sh
└── README.md
```

## 5. Execution Workflow

### Step 1: Clone Repository on AWS EC2

```bash
git clone https://github.com/wadhwarochak/Bash-System-Monitor.git

cd Bash-System-Monitor
```

### Step 2: Run System Monitoring

```bash
./scripts/monitoring/run_all_monitors.sh
```

The monitoring script collects system information and executes the available monitoring checks.

### Step 3: Generate Application Logs

```bash
./scripts/log_generator.sh
```

Generates sample application logs and maintains consolidated and daily log files.

### Step 4: Analyze Application Logs

```bash
./scripts/log_analyzer.sh
```

Analyzes the generated application logs and creates a daily report.

### Step 5: Execute Log Archiver

First, perform a dry run:

```bash
./scripts/log_archiver.sh
```

To execute archiving:

```bash
./scripts/log_archiver.sh --execute
```

### Step 6: Execute Log Cleaner

First, perform a dry run:

```bash
./scripts/log_cleaner.sh
```

To execute cleanup:

```bash
./scripts/log_cleaner.sh --execute
```

**Note:** Review the configured retention rules and target directories before using execution mode.

## 6. Configuration

Project configuration is maintained in:

```text
config/monitoring.conf
```

The configuration supports monitoring thresholds and log management settings.

Example settings demonstrated during execution:

| Parameter | Value |
|---|---:|
| Memory Warning Threshold | 70% |
| Memory Critical Threshold | 85% |
| Log Archiver Retention | 7 Days |
| Log Archiver Maximum Size | 5 MB |
| Log Cleaner Retention | 30 Days |

## 7. Project Execution Screenshots

The following illustrations document the project execution sequence on AWS EC2.

### 01. Fresh EC2 Instance – GitHub Clone

![EC2 GitHub Clone](docs/images/01-GitHub-Clone.webp)

### 02. System Monitoring

![System Monitoring](docs/images/02-System-Monitoring.webp)

### 03. Log Generation and Analysis

![Log Generation and Analysis](docs/images/03-Log-Generation-Analysis.webp)

### 04. Log Archiver – Dry Run

![Log Archiver](docs/images/04-Log-Archiver-Dry-Run.webp)

### 05. Log Cleaner – Dry Run

![Log Cleaner](docs/images/05-Log-Cleaner-Dry-Run.webp)

### 06. Final Verification

![Final Verification](docs/images/06-Final-Verification.webp)

*Screenshot note: These are recreated terminal-output illustrations based on the shared execution evidence, not original unmodified PuTTY/EC2 screenshots.*

## 8. Key Learning Outcomes

Through this project, the following practical skills are demonstrated:

- Linux system administration using Bash.
- Shell scripting and automation.
- System resource monitoring.
- Application log generation and analysis.
- Log rotation, archiving and cleanup concepts.
- Safe execution through dry-run functionality.
- Configuration-driven scripting.
- AWS EC2 Linux environment management.
- Git-based version control.

## 9. Future Enhancements

- Integrate automated execution using GitHub Actions.
- Add email notifications for critical monitoring alerts.
- Enhance monitoring reports with historical trends.
- Expand test coverage for shell scripts.
- Introduce automated failure detection and recovery mechanisms.

## 10. Repository

**GitHub:** https://github.com/wadhwarochak/Bash-System-Monitor

---

Developed as a hands-on Linux, Bash scripting and AWS EC2 automation project.
