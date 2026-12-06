
# Metadata Architecture

## 1. Overview

The metadata architecture supports metadata management,
data discovery, lineage, impact analysis and data quality
monitoring for the retail data warehouse.

## 2. Architecture

```mermaid
flowchart LR
    A[Source Systems] --> B[Metadata Extraction]
    B --> D[Metadata Repository]
    C[Data Models and Business Definitions] --> D
    D --> E[Data Catalog]
    D --> F[Data Lineage]
    D --> G[Impact Analysis]
    D --> H[Data Quality Monitoring]
```

## 3. Metadata Capabilities

| Capability | Description |
|---|---|
| Data Catalog | Metadata discovery and business definitions |
| Data Lineage | Upstream source traceability |
| Impact Analysis | Downstream dependency analysis |
| Data Quality Monitoring | Validation rules and execution results |

## 4. Metadata Types

| Type | Description |
|---|---|
| Business | Business terms, definitions and ownership |
| Technical | Models, tables, columns and mappings |
| Operational | Data quality execution results |

## 5. Implementation

- Metadata Repository: Snowflake GOVERNANCE schema
- Metadata Extraction: SQL and Python
- Physical Metadata: Snowflake Information Schema
- Business Metadata: Manual registration
- Lineage: Source-to-target mappings
- Reporting: SQL views

Data lineage and impact analysis use the same
source-to-target metadata relationships.

Status: Design Draft
