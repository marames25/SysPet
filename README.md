# SysPet 🐾

**A Linux System Monitoring Tool with a Virtual Pet Interface**

SysPet is a system monitoring project that transforms system health metrics into an interactive virtual pet. The pet's mood reflects the computer's current condition, making system monitoring more visual and engaging.

The project uses Bash scripts to collect system metrics, a web-based interface to display them, a prediction component to analyze system trends, and security checks to detect suspicious activity.

## Project Goals

- Monitor essential Linux system resources.
- Visualize system health through a virtual pet.
- Detect unusual system activity and generate alerts.
- Analyze historical metrics to predict upcoming system conditions.
- Generate a report summarizing recent system performance.

## Planned Features

### 1. Senses — System Monitoring
Collect system metrics using Bash scripts, including:
- CPU usage
- Memory usage
- Disk usage
- Network activity
- System load
- CPU temperature (when available)

Store collected metrics in CSV format for further analysis.

### 2. Face & Skeleton — Web Interface
Build a web interface using HTML, CSS, and JavaScript to:
- Display the virtual pet.
- Reflect system conditions through different moods.
- Show live system metrics.
- Display recent alerts.
- Present system health reports.

### 3. Brain — Prediction
Analyze historical system metrics and estimate upcoming system conditions, including potential resource usage issues.

### 4. Guard Dog — Security Monitoring
Perform security checks to identify:
- Failed login attempts.
- Newly opened listening ports.
- Unusual high-CPU processes.
- Changes in monitored files.

## Technology Stack

- **Operating System:** Linux (Ubuntu via WSL)
- **Scripting:** Bash
- **Data Storage:** CSV
- **Frontend:** HTML, CSS, JavaScript
- **System Monitoring:** Linux system utilities
- **Version Control:** Git & GitHub
- **Containerization:** Docker & Docker Compose

## Project Structure

```text
SysPet/
├── collector/       # System metrics collection
├── brain/           # System trend analysis and prediction
├── web/             # Virtual pet web interface
├── guard/           # Security monitoring
├── data/
│   ├── logs/        # Collected system metrics
│   └── reports/     # Generated reports
├── evidence/        # Project evidence and screenshots
├── README.md
├── DESIGN.md
├── AI_LOG.md
└── .gitignore
```

## Getting Started

### Prerequisites
- Linux or WSL 2 with Ubuntu
- Bash
- Git
- Docker and Docker Compose (for the final containerized setup)

### Clone the Repository

```bash
git clone https://github.com/marames25/SysPet.git
cd SysPet
```

*Setup and execution instructions will be added as the project components are implemented.*

## Project Status

<ins>In Development</ins>

The project is currently being developed component by component, starting with system metrics collection.

## License

This project is developed for educational purposes as part of an Operating Systems course project.