
# Enterprise Logical Data Model (LDM)

## 1. Purpose

The Enterprise Logical Data Model extends the Conceptual Data Model by defining business entities, attributes, identifiers, relationships, integrity constraints and historical data requirements.

The model establishes a technology-independent foundation for enterprise data integration, analytics, data governance and AI/ML enablement.

## 2. Related Documents

- [Business Requirements](../requirements/business-requirements.md)
- [High-Level Architecture](../enterprise-architecture/high-level-architecture.md)
- [Conceptual Data Model](conceptual-data-model.md)

## 3. Modeling Standards

- Apply Third Normal Form (3NF) to integrated enterprise entities.
- Define primary, foreign and alternate keys.
- Resolve many-to-many relationships using associative entities.
- Maintain consistent enterprise identifiers.
- Preserve source-system traceability.
- Separate master, reference and transactional data.
- Support historical data requirements.
- Maintain technology-independent logical data types.

## 4. Logical Entity Inventory

| ID | Entity | Domain | Classification |
|---|---|---|---|
| E01 | Customer | Customer | Master |
| E02 | Customer Address | Customer | Master |
| E03 | Customer Identity | Customer | Cross-reference |
| E04 | Customer Activity | Customer | Event |
| E05 | Product | Product | Master |
| E06 | Product Category | Product | Reference |
| E07 | Supplier | Supply Chain | Master |
| E08 | Supplier Product | Supply Chain | Associative |
| E09 | Sales Order | Sales | Transaction |
| E10 | Order Line | Sales | Transaction |
| E11 | Sales Channel | Sales | Reference |
| E12 | Location | Inventory | Master |
| E13 | Inventory | Inventory | Operational State |
| E14 | Inventory Snapshot | Inventory | Historical |
| E15 | Inventory Movement | Inventory | Transaction |
| E16 | Payment | Finance | Transaction |
| E17 | Shipment | Fulfillment | Transaction |
| E18 | Shipment Line | Fulfillment | Associative |
| E19 | Marketing Campaign | Marketing | Master |
| E20 | Campaign Engagement | Marketing | Event |

## 5. Enterprise Logical Relationship Model

```mermaid
erDiagram
    CUSTOMER ||--o{ CUSTOMER_ADDRESS : has
    CUSTOMER ||--o{ CUSTOMER_IDENTITY : identified_by
    CUSTOMER ||--o{ CUSTOMER_ACTIVITY : generates
    CUSTOMER o|--o{ SALES_ORDER : places
    CUSTOMER ||--o{ CAMPAIGN_ENGAGEMENT : participates

    PRODUCT_CATEGORY ||--o{ PRODUCT : classifies
    PRODUCT ||--o{ SUPPLIER_PRODUCT : sourced_through
    SUPPLIER ||--o{ SUPPLIER_PRODUCT : supplies

    SALES_CHANNEL ||--o{ SALES_ORDER : receives
    SALES_ORDER ||--|{ ORDER_LINE : contains
    PRODUCT ||--o{ ORDER_LINE : purchased_as

    PRODUCT ||--o{ INVENTORY : tracked_in
    LOCATION ||--o{ INVENTORY : holds
    INVENTORY ||--o{ INVENTORY_SNAPSHOT : recorded_as
    INVENTORY ||--o{ INVENTORY_MOVEMENT : changes_through

    SALES_ORDER ||--o{ PAYMENT : receives
    SALES_ORDER ||--o{ SHIPMENT : fulfilled_by
    LOCATION ||--o{ SHIPMENT : dispatches
    SHIPMENT ||--|{ SHIPMENT_LINE : contains
    ORDER_LINE ||--o{ SHIPMENT_LINE : fulfilled_through

    MARKETING_CAMPAIGN ||--o{ CAMPAIGN_ENGAGEMENT : generates
```

## 6. Detailed Logical Data Models

### 6.1 Customer Domain

```mermaid
erDiagram
    CUSTOMER {
        identifier customer_id PK
        string first_name
        string last_name
        string email_address
        string phone_number
        date registration_date
        string customer_status
        timestamp created_at
        timestamp updated_at
    }

    CUSTOMER_ADDRESS {
        identifier address_id PK
        identifier customer_id FK
        string address_type
        string address_line_1
        string address_line_2
        string city
        string state
        string postal_code
        string country_code
        date effective_start_date
        date effective_end_date
    }

    CUSTOMER_IDENTITY {
        identifier identity_id PK
        identifier customer_id FK
        string source_system_code
        string source_customer_id
        timestamp mapped_at
    }

    CUSTOMER_ACTIVITY {
        identifier activity_id PK
        identifier customer_id FK
        string activity_type
        timestamp activity_timestamp
        string source_system_code
        string session_identifier
    }

    CUSTOMER ||--o{ CUSTOMER_ADDRESS : has
    CUSTOMER ||--o{ CUSTOMER_IDENTITY : identified_by
    CUSTOMER ||--o{ CUSTOMER_ACTIVITY : generates
```

Business rules:

- Customer ID represents the enterprise-wide customer identifier.
- A customer may have multiple addresses and source-system identities.
- Source system code and source customer ID must be unique in combination.
- Customer activity records represent timestamped behavioral events.
- Email addresses must not be assumed to uniquely identify customers.
- Customer PII must be classified and access-controlled.

### 6.2 Product and Supplier Domain

```mermaid
erDiagram
    PRODUCT {
        identifier product_id PK
        identifier category_id FK
        string sku UK
        string product_name
        string product_description
        string brand_name
        string unit_of_measure
        string product_status
        timestamp created_at
        timestamp updated_at
    }

    PRODUCT_CATEGORY {
        identifier category_id PK
        identifier parent_category_id FK
        string category_code UK
        string category_name
        string category_description
    }

    SUPPLIER {
        identifier supplier_id PK
        string supplier_code UK
        string supplier_name
        string country_code
        string supplier_status
    }

    SUPPLIER_PRODUCT {
        identifier supplier_product_id PK
        identifier supplier_id FK
        identifier product_id FK
        string supplier_product_code
        decimal unit_cost
        string currency_code
        integer lead_time_days
        date effective_start_date
        date effective_end_date
    }

    PRODUCT_CATEGORY o|--o{ PRODUCT_CATEGORY : contains
    PRODUCT_CATEGORY ||--o{ PRODUCT : classifies
    PRODUCT ||--o{ SUPPLIER_PRODUCT : sourced_through
    SUPPLIER ||--o{ SUPPLIER_PRODUCT : supplies
```

Business rules:

- Each product has a unique enterprise product identifier.
- Each product belongs to one primary category.
- Product categories may form a hierarchy without circular relationships.
- A product may be supplied by multiple suppliers.
- Supplier Product resolves the many-to-many relationship.
- Supplier costs and sourcing arrangements support effective dating.
- Effective periods for the same supplier-product arrangement must not overlap.

### 6.3 Sales Domain

```mermaid
erDiagram
    SALES_CHANNEL {
        identifier channel_id PK
        string channel_code UK
        string channel_name
        string channel_type
    }

    SALES_ORDER {
        identifier order_id PK
        identifier customer_id FK
        identifier channel_id FK
        string source_system_code
        string source_order_id
        timestamp order_timestamp
        string order_status
        string currency_code
    }

    ORDER_LINE {
        identifier order_line_id PK
        identifier order_id FK
        identifier product_id FK
        integer line_number
        decimal quantity
        decimal unit_price
        decimal discount_amount
        decimal tax_amount
    }

    CUSTOMER o|--o{ SALES_ORDER : places
    SALES_CHANNEL ||--o{ SALES_ORDER : receives
    SALES_ORDER ||--|{ ORDER_LINE : contains
    PRODUCT ||--o{ ORDER_LINE : purchased_as
```

Business rules:

- Each submitted order must contain at least one order line.
- Customer ID is optional for guest orders.
- Every order originates from one sales channel.
- Source system code and source order ID form an alternate key.
- Order ID and line number form an alternate key.
- Order quantity must be greater than zero.
- Discount amount must not exceed gross line amount.
- Transaction prices must be preserved independently of current product prices.

Derived measures:

- Gross Line Amount = Quantity x Unit Price
- Net Line Amount = Gross Line Amount - Discount Amount
- Line Total = Net Line Amount + Tax Amount
- Order Total = Sum of Line Totals

Shipping charges and order-level adjustments are deferred to a future extension.

### 6.4 Inventory Domain

```mermaid
erDiagram
    LOCATION {
        identifier location_id PK
        string location_code UK
        string location_name
        string location_type
        string city
        string state
        string country_code
    }

    INVENTORY {
        identifier inventory_id PK
        identifier product_id FK
        identifier location_id FK
        decimal quantity_on_hand
        decimal quantity_reserved
        timestamp last_updated_at
    }

    INVENTORY_SNAPSHOT {
        identifier snapshot_id PK
        identifier inventory_id FK
        date snapshot_date
        decimal quantity_on_hand
        decimal quantity_reserved
    }

    INVENTORY_MOVEMENT {
        identifier movement_id PK
        identifier inventory_id FK
        string movement_type
        decimal quantity_change
        timestamp movement_timestamp
        string reference_number
    }

    PRODUCT ||--o{ INVENTORY : tracked_in
    LOCATION ||--o{ INVENTORY : holds
    INVENTORY ||--o{ INVENTORY_SNAPSHOT : recorded_as
    INVENTORY ||--o{ INVENTORY_MOVEMENT : changes_through
```

Business rules:

- Product ID and Location ID form the inventory alternate key.
- Inventory ID and Snapshot Date form the daily snapshot alternate key.
- Inventory movements represent signed quantity changes.
- Positive movements increase stock.
- Negative movements decrease stock.
- Transfers generate corresponding outbound and inbound movements.
- Historical inventory snapshots must be retained.
- Current inventory must reconcile with recorded movements and opening balances.

Derived measure:

Available Quantity = Quantity On Hand - Quantity Reserved

### 6.5 Finance and Fulfillment Domain

```mermaid
erDiagram
    PAYMENT {
        identifier payment_id PK
        identifier order_id FK
        timestamp payment_timestamp
        string payment_method
        decimal payment_amount
        string currency_code
        string payment_status
        string payment_reference
    }

    SHIPMENT {
        identifier shipment_id PK
        identifier order_id FK
        identifier location_id FK
        timestamp shipment_timestamp
        string carrier_name
        string tracking_number
        string shipment_status
        timestamp delivery_timestamp
    }

    SHIPMENT_LINE {
        identifier shipment_line_id PK
        identifier shipment_id FK
        identifier order_line_id FK
        decimal shipped_quantity
    }

    SALES_ORDER ||--o{ PAYMENT : receives
    SALES_ORDER ||--o{ SHIPMENT : fulfilled_by
    LOCATION ||--o{ SHIPMENT : dispatches
    SHIPMENT ||--|{ SHIPMENT_LINE : contains
    ORDER_LINE ||--o{ SHIPMENT_LINE : fulfilled_through
```

Business rules:

- Orders may support multiple payment transactions.
- Successful payments must be reconciled against order totals.
- Payment currency must match order currency in the initial implementation.
- Orders may be fulfilled through multiple shipments.
- Shipment lines must reference order lines belonging to the same order.
- Total shipped quantity must not exceed ordered quantity.
- Raw payment card numbers and security codes must not be stored.

### 6.6 Marketing Domain

```mermaid
erDiagram
    MARKETING_CAMPAIGN {
        identifier campaign_id PK
        string campaign_name
        string campaign_type
        date start_date
        date end_date
        decimal campaign_budget
        string currency_code
        string campaign_status
    }

    CAMPAIGN_ENGAGEMENT {
        identifier engagement_id PK
        identifier campaign_id FK
        identifier customer_id FK
        string engagement_type
        timestamp engagement_timestamp
        string engagement_channel
    }

    MARKETING_CAMPAIGN ||--o{ CAMPAIGN_ENGAGEMENT : generates
    CUSTOMER ||--o{ CAMPAIGN_ENGAGEMENT : participates
```

Business rules:

- Campaign end date must not precede start date.
- Customers may participate in multiple campaigns.
- Campaign engagement captures individual interaction events.
- Engagement types may include impressions, clicks and conversions.
- Marketing consent requirements must be enforced before activation.
- Consent history will require a dedicated model extension.

## 7. Key Management Strategy

| Key Type | Purpose | Example |
|---|---|---|
| Primary Key | Unique enterprise entity identification | customer_id |
| Foreign Key | Maintain entity relationships | order_id |
| Alternate Key | Enforce business uniqueness | product SKU |
| Composite Key | Enforce multi-attribute uniqueness | product_id + location_id |
| Source-System Key | Maintain source traceability | source_system_code + source_customer_id |

Enterprise identifiers are logical identifiers. Physical data types and surrogate key generation strategies will be defined in the Physical Data Model.

Customer Identity demonstrates the initial cross-reference pattern. Additional product, supplier and location cross-reference structures will be introduced as integration requirements are finalized.

## 8. Normalization Strategy

### First Normal Form (1NF)

- Maintain atomic attribute values.
- Eliminate repeating attribute groups.
- Store individual customer addresses as separate records.

### Second Normal Form (2NF)

- Ensure non-key attributes depend on the complete candidate key.
- Separate supplier-specific product attributes from the Product entity.

### Third Normal Form (3NF)

- Eliminate transitive dependencies.
- Maintain product category details separately from Product.
- Maintain sales channel details separately from Sales Order.
- Maintain supplier details separately from Supplier Product.

Analytical denormalization will be introduced separately in the dimensional data model.

## 9. Historical Data Management

| Entity | Proposed History Strategy |
|---|---|
| Customer | Current state with future attribute history |
| Customer Address | Effective dating |
| Product | Current state with future attribute history |
| Supplier Product | Effective dating |
| Inventory | Current operational state |
| Inventory Snapshot | Daily historical snapshot |
| Inventory Movement | Append-only transaction history |
| Sales Order | Transaction record with controlled status updates |
| Customer Activity | Append-only event history |
| Campaign Engagement | Append-only event history |

Slowly Changing Dimension Type 1 and Type 2 strategies will be defined in the dimensional model.

## 10. Data Quality and Integrity

| Rule ID | Entity | Validation |
|---|---|---|
| DQ-001 | Customer | Customer ID must be unique and populated |
| DQ-002 | Customer Identity | Source identity combination must be unique |
| DQ-003 | Product | SKU must be unique |
| DQ-004 | Sales Order | Sales channel must exist |
| DQ-005 | Order Line | Quantity must be positive |
| DQ-006 | Order Line | Product reference must be valid |
| DQ-007 | Inventory | Product-location combination must be unique |
| DQ-008 | Inventory Snapshot | One snapshot per inventory record per day |
| DQ-009 | Payment | Successful payment totals must reconcile |
| DQ-010 | Shipment Line | Shipped quantity must not exceed ordered quantity |
| DQ-011 | Marketing Campaign | Campaign date range must be valid |
| DQ-012 | Supplier Product | Effective date ranges must not overlap |
| DQ-013 | Product Category | Category hierarchy must not contain cycles |

## 11. AI and Machine Learning Enablement

### 11.1 Customer Churn Prediction

Proposed feature grain:

One record per registered customer per observation date.

| Feature | Source Entity |
|---|---|
| Days since last purchase | Sales Order |
| Purchase frequency | Sales Order |
| Average order value | Sales Order, Order Line |
| Historical customer spend | Order Line |
| Activity frequency | Customer Activity |
| Campaign engagement count | Campaign Engagement |
| Customer tenure | Customer |

Initial churn definition:

A previously active customer who makes no qualifying purchase during the subsequent 90-day prediction window.

The definition is a proposed modeling assumption and requires business validation.

Feature generation must use only information available on or before the observation date to prevent data leakage.

### 11.2 Inventory Demand Forecasting

Proposed feature grain:

One record per product, location and business date.

| Feature | Source Entity |
|---|---|
| Historical fulfilled quantity | Shipment Line |
| Product category | Product |
| Stock availability | Inventory Snapshot |
| Inventory movement trends | Inventory Movement |
| Supplier lead time | Supplier Product |
| Fulfillment location | Shipment |
| Seasonal indicators | Derived Calendar |

Initial forecasting horizon:

30 days.

Fulfilled sales are a proxy for observed demand and may understate true demand during stockouts. Lost-sales estimation and promotion data are future extensions.

### 11.3 Generative AI and RAG

The logical data model will support an AI-powered business data assistant through:

- Entity definitions
- Attribute definitions
- Business glossary
- Relationship metadata
- Data quality rules
- Approved business metrics
- Data lineage documentation

RAG will retrieve approved metadata and documentation.

Structured analytical questions will use a governed query service with role-based authorization and read-only access.

Sensitive customer attributes will not be exposed to the language model by default.

## 12. Security and Data Classification

| Data Element | Classification |
|---|---|
| Customer name | Confidential PII |
| Email address | Confidential PII |
| Phone number | Confidential PII |
| Customer address | Confidential PII |
| Supplier unit cost | Business Confidential |
| Payment reference | Restricted Financial |
| Customer activity | Confidential Behavioral |
| Product catalog | Internal or Public |
| Aggregated sales metrics | Business Confidential |

Final classification and retention policies require business and security approval.

## 13. Design Assumptions and Limitations

- The initial implementation supports individual retail customers.
- Guest orders are permitted.
- Each product has one primary category.
- Inventory is tracked at product-location level.
- Sales orders represent submitted transactions.
- Fulfillment supports split shipments.
- Refunds, returns and detailed accounting are deferred.
- Order-level charges and adjustments are deferred.
- Marketing consent history requires a future extension.
- Synthetic datasets will be used for implementation.
- No production or proprietary customer data will be included.

## 14. Next Steps

- Develop the Snowflake Physical Data Model.
- Define physical data types and database schemas.
- Create SQL DDL scripts.
- Implement enforceable data quality checks.
- Develop dimensional models for analytics.
- Generate synthetic enterprise datasets.
- Implement ingestion and transformation pipelines.
- Develop ML feature datasets.
- Build a governed RAG prototype.

## 15. Document Status

Version: 1.0

Status: Proposed logical design

Validation: Pending BRD traceability, model review and implementation testing.

