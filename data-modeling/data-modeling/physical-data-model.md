

# Enterprise Physical Data Model (PDM)

## 1. Purpose

The Physical Data Model translates the Enterprise Logical Data Model into a Snowflake-specific database design.

The design supports enterprise data integration, analytical workloads, data governance, security and AI/ML enablement.

## 2. Related Documents

- [Business Requirements](../requirements/business-requirements.md)
- [High-Level Architecture](../enterprise-architecture/high-level-architecture.md)
- [Conceptual Data Model](conceptual-data-model.md)
- [Logical Data Model](logical-data-model.md)
- [Database Initialization Script](../sql/01_create_database_and_schemas.sql)

## 3. Technology Platform

| Component | Technology |
|---|---|
| Cloud Platform | Microsoft Azure |
| Data Warehouse | Snowflake |
| Data Lake | Azure Data Lake Storage |
| Data Processing | Azure Databricks |
| Data Integration | Azure Data Factory |
| Data Governance | Microsoft Purview |
| Business Intelligence | Power BI |
| Machine Learning | Python and MLflow |
| Generative AI | Azure OpenAI and RAG |

## 4. Database Architecture

Database: ENTERPRISE_DW

```mermaid
flowchart TD
    DB[(ENTERPRISE_DW)]

    DB --> CUSTOMER
    DB --> PRODUCT
    DB --> SUPPLY_CHAIN
    DB --> SALES
    DB --> INVENTORY
    DB --> FINANCE
    DB --> FULFILLMENT
    DB --> MARKETING
    DB --> GOVERNANCE
    DB --> ANALYTICS
    DB --> AI_ML
```

## 5. Physical Table Inventory

| Schema | Table | Primary Key |
|---|---|---|
| CUSTOMER | CUSTOMER | CUSTOMER_ID |
| CUSTOMER | CUSTOMER_ADDRESS | ADDRESS_ID |
| CUSTOMER | CUSTOMER_IDENTITY | IDENTITY_ID |
| CUSTOMER | CUSTOMER_ACTIVITY | ACTIVITY_ID |
| PRODUCT | PRODUCT | PRODUCT_ID |
| PRODUCT | PRODUCT_CATEGORY | CATEGORY_ID |
| SUPPLY_CHAIN | SUPPLIER | SUPPLIER_ID |
| SUPPLY_CHAIN | SUPPLIER_PRODUCT | SUPPLIER_PRODUCT_ID |
| SALES | SALES_CHANNEL | CHANNEL_ID |
| SALES | SALES_ORDER | ORDER_ID |
| SALES | ORDER_LINE | ORDER_LINE_ID |
| INVENTORY | LOCATION | LOCATION_ID |
| INVENTORY | INVENTORY | INVENTORY_ID |
| INVENTORY | INVENTORY_SNAPSHOT | SNAPSHOT_ID |
| INVENTORY | INVENTORY_MOVEMENT | MOVEMENT_ID |
| FINANCE | PAYMENT | PAYMENT_ID |
| FULFILLMENT | SHIPMENT | SHIPMENT_ID |
| FULFILLMENT | SHIPMENT_LINE | SHIPMENT_LINE_ID |
| MARKETING | MARKETING_CAMPAIGN | CAMPAIGN_ID |
| MARKETING | CAMPAIGN_ENGAGEMENT | ENGAGEMENT_ID |

Total core enterprise tables: 20

Additional schemas reserved for subsequent implementation:

- GOVERNANCE
- ANALYTICS
- AI_ML

## 6. Physical Data Type Standards

| Logical Data Type | Snowflake Data Type |
|---|---|
| Enterprise Identifier | NUMBER(38,0) |
| Business Code | VARCHAR(50) |
| Name | VARCHAR(255) |
| Description | VARCHAR(2000) |
| Currency Code | VARCHAR(3) |
| Country Code | VARCHAR(2) |
| Financial Amount | NUMBER(18,2) |
| Unit Price | NUMBER(18,4) |
| Quantity | NUMBER(18,4) |
| Integer | NUMBER(10,0) |
| Date | DATE |
| Timestamp | TIMESTAMP_NTZ |
| Boolean | BOOLEAN |
| Semi-Structured Data | VARIANT |

All event timestamps will be standardized to UTC before loading.

## 7. Naming Conventions

- Database, schema and table names use uppercase SQL identifiers.
- Table names use singular business entity names.
- Column names use uppercase snake case.
- Primary keys use the entity name followed by ID.
- Foreign keys retain the referenced business identifier name.
- Constraint names follow consistent naming standards.

Examples:

- PK_CUSTOMER
- FK_ORDER_CUSTOMER
- UK_PRODUCT_SKU

## 8. Key Management Strategy

### Primary Keys

Enterprise numeric identifiers will uniquely identify integrated business entities.

Identifiers will be assigned through controlled integration processes.


### Standard Tables vs Hybrid Tables

Snowflake standard tables are selected for this enterprise
data warehouse because they are optimized for analytical
workloads and large-scale data processing.

Unlike hybrid tables, standard tables do not enforce
primary key, foreign key or unique key constraints.

Hybrid tables enforce these constraints and are better
suited for transactional workloads.

The enterprise data platform will maintain data integrity
through controlled ingestion, duplicate detection,
referential integrity checks and data quality validation.


### Foreign Keys

Foreign keys will document relationships across enterprise tables and schemas.

### Alternate Keys

Business uniqueness will be defined using alternate key constraints.

Examples:

- PRODUCT: SKU
- CUSTOMER_IDENTITY: SOURCE_SYSTEM_CODE + SOURCE_CUSTOMER_ID
- SALES_ORDER: SOURCE_SYSTEM_CODE + SOURCE_ORDER_ID
- ORDER_LINE: ORDER_ID + LINE_NUMBER
- INVENTORY: PRODUCT_ID + LOCATION_ID
- INVENTORY_SNAPSHOT: INVENTORY_ID + SNAPSHOT_DATE

### Constraint Enforcement

Snowflake standard tables do not enforce primary key, foreign key and unique constraints.

NOT NULL constraints are enforced.

Data integrity will therefore be validated through dedicated SQL data quality checks and controlled ingestion processes.

## 9. Audit and Operational Metadata

The following technical metadata columns will be included where applicable:

| Column | Data Type | Purpose |
|---|---|---|
| DW_CREATED_AT | TIMESTAMP_NTZ | Warehouse record creation |
| DW_UPDATED_AT | TIMESTAMP_NTZ | Warehouse record modification |
| DW_BATCH_ID | VARCHAR(100) | Ingestion batch identifier |
| DW_SOURCE_SYSTEM | VARCHAR(50) | Source-system identification |

DW_UPDATED_AT will be maintained explicitly by transformation and loading processes.

## 10. Historical Data Management

| Entity | History Strategy |
|---|---|
| CUSTOMER | Current state |
| CUSTOMER_ADDRESS | Effective dating |
| PRODUCT | Current state |
| SUPPLIER_PRODUCT | Effective dating |
| INVENTORY | Current state |
| INVENTORY_SNAPSHOT | Daily historical snapshot |
| INVENTORY_MOVEMENT | Append-only |
| CUSTOMER_ACTIVITY | Append-only |
| CAMPAIGN_ENGAGEMENT | Append-only |
| SALES_ORDER | Controlled status updates |

Slowly Changing Dimensions will be implemented separately in the ANALYTICS schema.

Snowflake Time Travel will support operational recovery according to configured retention policies. It will not replace business history modeling.

## 11. Performance and Optimization

The initial implementation will use Snowflake standard tables and automatic micro-partitioning.

Performance optimization will include:

- Query profiling
- Micro-partition pruning
- Efficient join strategies
- Warehouse sizing
- Automatic warehouse suspension
- Incremental data processing
- Workload isolation where appropriate

Candidate clustering columns for large tables:

| Table | Candidate Columns |
|---|---|
| SALES_ORDER | ORDER_TIMESTAMP |
| INVENTORY_SNAPSHOT | SNAPSHOT_DATE |
| INVENTORY_MOVEMENT | MOVEMENT_TIMESTAMP |
| CUSTOMER_ACTIVITY | ACTIVITY_TIMESTAMP |
| CAMPAIGN_ENGAGEMENT | ENGAGEMENT_TIMESTAMP |

Explicit clustering will only be introduced after workload analysis demonstrates a measurable benefit.

## 12. Security Architecture

Proposed database roles:

| Role | Responsibility |
|---|---|
| EDA_ADMIN | Database administration |
| EDA_ENGINEER | Data ingestion and transformation |
| EDA_ANALYST | Approved analytical access |
| EDA_DATA_SCIENTIST | Governed ML datasets |
| EDA_GOVERNANCE | Data quality and metadata management |
| EDA_AI_SERVICE | Restricted AI service access |

Security controls:

- Role-based access control
- Least-privilege permissions
- Column-level masking where supported
- Row access policies where required
- Sensitive data classification
- Secure analytical views
- Access monitoring
- Encryption at rest and in transit

Raw payment card information will not be stored.

## 13. Data Quality Strategy

Data quality checks will validate:

- Primary key uniqueness
- Foreign key integrity
- Alternate key uniqueness
- Mandatory attributes
- Valid date ranges
- Inventory reconciliation
- Payment reconciliation
- Shipment quantity reconciliation
- Duplicate source records
- Invalid product category hierarchies

Data quality results will be recorded in the GOVERNANCE schema.

## 14. SQL Implementation Roadmap

| Script | Purpose |
|---|---|
| 01_create_database_and_schemas.sql | Initialize database and schemas |
| 02_create_master_tables.sql | Create master and reference tables |
| 03_create_transaction_tables.sql | Create transactional and historical tables |
| 04_create_associative_tables.sql | Create relationship and cross-reference tables |
| 05_create_analytics_tables.sql | Create dimensional models |
| 06_load_synthetic_data.sql | Load synthetic enterprise datasets |
| 07_data_quality_checks.sql | Validate enterprise data integrity |
| 08_business_analytics_queries.sql | Demonstrate business reporting |
| 09_ml_feature_views.sql | Prepare ML feature datasets |

Scripts will be executed in dependency order.

## 15. AI and Machine Learning Architecture

The AI_ML schema will contain governed feature views and analytical datasets.

Planned feature datasets:

- CUSTOMER_CHURN_FEATURES
- PRODUCT_DEMAND_FEATURES
- CUSTOMER_ENGAGEMENT_FEATURES

The AI-powered business data assistant will use approved metadata, business definitions and documentation.

Structured business questions will be processed through an authorized read-only query service.

Sensitive data will be excluded from AI-facing views by default.

## 16. Deployment and Testing Strategy

- Maintain version-controlled SQL scripts in GitHub.
- Validate SQL syntax and table dependencies.
- Execute scripts in a non-production Snowflake environment.
- Generate synthetic enterprise datasets.
- Validate referential integrity and business rules.
- Test analytical queries and ML feature views.
- Document test results and implementation limitations.

## 17. Design Assumptions

- Snowflake standard tables are used.
- Domain-based schemas organize integrated enterprise data.
- Synthetic datasets are used for implementation.
- Initial workloads are small-scale portfolio workloads.
- Performance optimization is workload-driven.
- Security policies depend on available Snowflake features.
- Returns, refunds and detailed accounting are future extensions.

## 18. Document Status

Version: 1.0

Status: Proposed physical design

Implementation: Database initialization script prepared

Validation: Snowflake execution and BRD traceability pending
