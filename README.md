# Electronics Retail Data Warehouse

**An End-to-End Data Engineering Project Using Python, PostgreSQL, SQL, and Medallion Architecture**

<p align="center">

  ![Python](https://img.shields.io/badge/Python-3.x-blue?logo=python)
  ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-316192?logo=postgresql)
  ![SQL](https://img.shields.io/badge/SQL-Data%20Transformation-orange)
  ![Pytest](https://img.shields.io/badge/Pytest-Testing-0A9EDC?logo=pytest)
  ![Architecture](https://img.shields.io/badge/Architecture-Medallion-green)

</p>

---

## Table of Contents

1. [Project Overview](#-project-overview)
2. [Business Context](#-business-context)
3. [Project Objectives](#-project-objectives)
4. [Architecture Overview](#-architecture-overview)
5. [ETL Pipeline Workflow](#-etl-pipeline-workflow)
6. [Medallion Architecture](#-medallion-architecture)
7. [Data Sources](#-data-sources)
8. [Data Warehouse Modeling](#-data-warehouse-modeling)
9. [Technologies Used](#-technologies-used)
10. [Project Structure](#-project-structure)
11. [Pipeline Execution](#-pipeline-execution)
12. [Testing and Data Quality](#-testing-and-data-quality)
13. [Analytical Capabilities](#-analytical-capabilities)
14. [Challenges and Design Decisions](#-challenges-and-design-decisions)
15. [Current Limitations](#-current-limitations)
16. [Future Enhancements](#-future-enhancements)
17. [Installation and Setup](#-installation-and-setup)
18. [Author](#-author)

---

## 📌 Project Overview

The **Electronics Retail Data Warehouse** is an end-to-end Data Engineering project designed to transform raw electronics retail data into a structured and analytics-ready data warehouse.

The project implements an ETL pipeline using Python and SQL, with PostgreSQL as the target database.

It follows the **Medallion Architecture**, organizing data into three logical layers:

- **Bronze:** Raw data ingestion.
- **Silver:** Data cleaning and transformation.
- **Gold:** Business-oriented dimensional modeling.

The final data warehouse uses a Star Schema to organize sales information and related business dimensions, making the data easier to query and analyze.

This project demonstrates practical concepts in data ingestion, database design, ETL orchestration, data transformation, and automated testing.

## 🏢 Business Context

Electronics retail businesses generate data from multiple operational areas, including:

- Customer information.
- Product catalogs.
- Sales transactions.
- Store information.
- Currency exchange rates.

When this information is stored in separate CSV files, analyzing business performance can become difficult.

A centralized data warehouse provides a structured environment where data from different sources can be integrated, cleaned, and prepared for analytical workloads.

This project addresses that challenge by building a centralized analytical data platform.

## 🎯 Project Objectives

The main objectives are:

1. Build an end-to-end ETL pipeline using Python.
2. Load raw CSV datasets into PostgreSQL.
3. Implement Medallion Architecture.
4. Clean and transform raw data using SQL.
5. Design a dimensional data model using Star Schema.
6. Create fact and dimension tables for analytical workloads.
7. Implement automated tests to validate important pipeline behavior.
8. Organize the project into reusable and maintainable components.

## 🏗️ Architecture Overview

The project uses a layered architecture that separates data ingestion, transformation, and analytical modeling.

### High-Level Architecture

```mermaid
flowchart TD
    A["Source CSV Files"] --> B["Python ETL Pipeline"]
    B --> C["Bronze Layer"]
    C --> D["Silver Layer"]
    D --> E["Gold Layer"]
    E --> F["Star Schema"]
    F --> G["Analytical SQL Queries"]

    subgraph PostgreSQL["PostgreSQL Data Warehouse"]
        C
        D
        E
        F
    end
```

### Architecture Components

| Component | Responsibility |
|---|---|
| Source Data | Provides the original CSV datasets |
| Python Pipeline | Coordinates the ETL workflow |
| Database Module | Handles database connectivity |
| Executor Module | Executes SQL scripts |
| Load Module | Handles source data loading |
| Bronze Layer | Stores ingested source data |
| Silver Layer | Applies cleaning and transformation |
| Gold Layer | Builds analytical data structures |
| Tests | Validates project functionality |

## 🔄 ETL Pipeline Workflow

The ETL process consists of three main stages.

### 1. Extract

The pipeline reads the source CSV files containing retail business information.

The source datasets include customers, products, sales, stores, and exchange rates.

### 2. Transform

SQL scripts process the ingested data through the Bronze, Silver, and Gold layers.

Transformations prepare the data for analytical usage and dimensional modeling.

### 3. Load

The processed data is stored in PostgreSQL tables.

The final Gold layer contains the analytical model used for reporting and querying.

### ETL Workflow Diagram

```mermaid
flowchart LR
    A["Extract CSV Files"] --> B["Load Raw Data"]
    B --> C["Bronze"]
    C --> D["Silver Transformations"]
    D --> E["Gold Transformations"]
    E --> F["Analytical Data Warehouse"]
```

## 🥉 Medallion Architecture

### Bronze Layer – Raw Data

The Bronze layer is responsible for ingesting the original source data into PostgreSQL.

**Main responsibilities:**

- Load source CSV files.
- Preserve the raw source information.
- Provide the initial storage layer for downstream transformations.

### Silver Layer – Cleaned Data

The Silver layer processes the raw data and prepares it for analytical modeling.

**Main responsibilities:**

- Apply SQL transformations.
- Improve data consistency.
- Prepare cleaned data for the Gold layer.

### Gold Layer – Business-Level Data

The Gold layer contains the final dimensional model.

**Main responsibilities:**

- Organize data into fact and dimension tables.
- Implement Star Schema modeling.
- Provide structured data for analytical queries.

## 📂 Data Sources

The project uses five source datasets.

| Dataset | Description | Records |
|---|---|---:|
| Customers | Customer information | 15,266 |
| Exchange_Rates | Currency exchange rates | 11,215 |
| Products | Product catalog | 2,517 |
| Sales | Sales transactions | 62,884 |
| Stores | Store information | 67 |
| **Total** | | **91,949** |

These datasets represent the core operational information required to build the retail data warehouse.

## ⭐ Data Warehouse Modeling

The Gold layer follows the **Star Schema** dimensional modeling approach.

A Star Schema separates measurable business events from descriptive business entities.

### Fact Table

The Fact Table represents sales transactions and stores measurable business information alongside foreign keys to the related dimensions.

### Dimension Tables

Dimension tables provide descriptive context for analyzing sales data.

The project uses four dimensions associated with the sales fact table.

### Star Schema Concept

```mermaid
flowchart TD
    F["Fact Sales"]

    D1["Customer Dimension"]
    D2["Product Dimension"]
    D3["Store Dimension"]
    D4["Date Dimension"]

    D1 --> F
    D2 --> F
    D3 --> F
    D4 --> F
```

This model enables analytical queries across different business perspectives, such as customers, products, stores, and time.

## 🛠️ Technologies Used

| Technology | Role |
|---|---|
| Python | ETL development and pipeline orchestration |
| PostgreSQL | Relational database and data warehouse |
| SQL | Data transformation and dimensional modeling |
| Pandas | CSV and tabular data processing |
| SQLAlchemy | Database connectivity |
| Pytest | Automated testing |
| Git | Version control |
| GitHub | Source code hosting and project documentation |

## 📁 Project Structure

```text
electronics-retail-data-warehouse-py/
│
├── Datasets/
│   ├── Customers.csv
│   ├── Exchange_Rates.csv
│   ├── Products.csv
│   ├── Sales.csv
│   ├── Stores.csv
│   └── Data_Dictionary.csv
│
├── Docs/
│   └── Project Documentation
│
├── SQL/
│   ├── Bronze/
│   ├── Silver/
│   └── Gold/
│
├── Tests/
│   └── Automated Tests
│
├── database.py
├── executor.py
├── load.py
├── pipeline.py
│
├── requirements.txt
├── .gitignore
└── README.md
```

*Note: Update the directory tree if any listed file or folder has a different name or is not included in the repository.*

## ⚙️ Pipeline Execution

The pipeline is orchestrated through the main Python entry point:

```bash
python pipeline.py
```

The pipeline coordinates the data loading and SQL transformation workflow.

The supporting Python modules have separate responsibilities:

| File | Responsibility |
|---|---|
| `database.py` | Database connection management |
| `executor.py` | SQL script execution |
| `load.py` | Source data loading |
| `pipeline.py` | Main ETL orchestration |

## 🧪 Testing and Data Quality

Automated testing is implemented using **Pytest**.

The tests help validate important aspects of the project and provide a repeatable way to check its behavior.

Run the test suite using:

```bash
pytest
```

Database-dependent tests require a properly configured PostgreSQL environment.

## 📊 Analytical Capabilities

The Gold layer is designed to support analytical SQL queries across the retail business.

Examples of potential analytical questions include:

- What is the sales performance across different products?
- Which stores generate the highest sales?
- How can sales be analyzed across different customers?
- How does sales performance change over time?
- How can exchange rates be considered when analyzing transactions?

These questions demonstrate the types of business analysis enabled by the dimensional model.

## 🧠 Challenges and Design Decisions

### Layered Data Processing

Separating the warehouse into Bronze, Silver, and Gold layers makes the transformation workflow easier to understand and maintain.

### Dimensional Modeling

Using a Star Schema provides a structured way to organize transactional measures and descriptive attributes.

### Python and SQL Separation

Python is responsible for orchestration and data loading, while SQL handles database transformations and warehouse modeling.

This separation keeps the pipeline components focused on their respective responsibilities.

### Automated Testing

Using Pytest introduces a repeatable testing process and helps improve confidence in the pipeline.

## ⚠️ Current Limitations

The current implementation has some limitations:

- Incremental data loading is not implemented.
- Historical price tracking and Slowly Changing Dimensions (SCD) are not implemented.
- Each Silver and Gold SQL script uses its own transaction, so a failed step may leave a layer partially loaded.
- Some test expectations are tied to the current source dataset.

These limitations represent opportunities for future development.

## 🚀 Future Enhancements

Potential improvements include:

- Implement incremental loading strategies.
- Introduce Slowly Changing Dimensions (SCD Type 2).
- Improve logging and error handling.
- Add pipeline execution monitoring.
- Implement CI/CD workflows using GitHub Actions.
- Add a Business Intelligence dashboard.
- Improve transaction management across pipeline steps.

## 💻 Installation and Setup

### Prerequisites

Before running the project, make sure you have:

- Python 3.x
- PostgreSQL
- Git
- pip

### Step 1: Clone the Repository

```bash
git clone https://github.com/mahmoudatef-dev/electronics-retail-data-warehouse-py.git

cd electronics-retail-data-warehouse-py
```

### Step 2: Create a Virtual Environment

```bash
python -m venv .venv
```

Activate the environment.

**Linux / macOS:**

```bash
source .venv/bin/activate
```

**Windows:**

```bash
.venv\Scripts\activate
```

### Step 3: Install Dependencies

```bash
pip install -r requirements.txt
```

### Step 4: Configure the Database

Create a PostgreSQL database and configure the database connection according to the settings expected by `database.py`.

Make sure the database credentials and connection parameters match your local PostgreSQL setup.

### Step 5: Run the Pipeline

```bash
python pipeline.py
```

### Step 6: Run Tests

```bash
pytest
```

## 👨‍💻 Author

**Mahmoud Atef**

GitHub: [mahmoudatef-dev](https://github.com/mahmoudatef-dev)

Project Repository:

[Electronics Retail Data Warehouse](https://github.com/mahmoudatef-dev/electronics-retail-data-warehouse-py)

---

## ⭐ Project Summary

This project demonstrates an end-to-end Data Engineering workflow, covering:

- Source data ingestion.
- ETL pipeline orchestration.
- Medallion Architecture.
- SQL-based data transformation.
- Star Schema dimensional modeling.
- PostgreSQL data warehousing.
- Automated testing.

**Built to demonstrate practical Data Engineering skills and data warehouse development concepts.**
