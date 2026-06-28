# Arya Learning System - Infrastructure

This repository contains the infrastructure and environment setup scripts for the Arya Learning System. 

Currently, the infrastructure relies on a local environment setup using **MongoDB** for data persistence and **Ollama** for running the local Large Language Model (Gemma 3).

## Setup Scripts

### 1. MongoDB Setup (`setup-mongodb.sh`)
This script automates the installation and configuration of MongoDB Community Edition.

* **What it does:**
  * Installs Homebrew (if missing).
  * Installs `mongodb-community@7.0` via Homebrew.
  * Starts the MongoDB service.
  * Creates the `arya_learning` database and provisions all required collections (`children`, `courses`, `lessons`, `assessment_results`, `progress`, `rewards`).
  * Creates optimized indexes for queries used by the BFF service.
* **Usage:**
  ```bash
  ./setup-mongodb.sh
  ```

### 2. Ollama + Gemma Setup (`setup-ollama.sh`)
This script automates the setup of the local AI inference engine.

* **What it does:**
  * Checks for Ollama and offers to install it via Homebrew if missing.
  * Starts the Ollama background service.
  * Pulls the `gemma3:27b` model.
  * Runs a quick test prompt to ensure the model is responsive.
* **Usage:**
  ```bash
  ./setup-ollama.sh
  ```

## Environment Configuration

After running these scripts, your `.env` or application configuration files should be updated with:

**BFF (`application.yml`):**
```yaml
spring.data.mongodb.uri: mongodb://localhost:27017/arya_learning
```
*(Note: If MongoDB is hosted on a separate Mac Mini, replace `localhost` with the local IP address of the machine).*

**Agent (`.env`):**
```env
OLLAMA_BASE_URL=http://localhost:11434
OLLAMA_MODEL=gemma3:27b
```
