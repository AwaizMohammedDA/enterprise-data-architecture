
# Enterprise Dimensional Data Model

> Status: Design Draft
>
> Platform: Snowflake
>
> Subject Area: Retail and E-Commerce

## 1. Overview

The enterprise dimensional data model provides an
analytics-ready data layer built on top of the
integrated enterprise data model.

The dimensional layer supports:

- Sales and revenue analytics
- Customer behavior analysis
- Inventory and demand analysis
- Order fulfillment performance
- Payment reconciliation
- Marketing effectiveness
- Customer churn prediction
- Inventory demand forecasting

The design follows Kimball dimensional modeling
principles and uses conformed dimensions to support
cross-functional enterprise analytics.

## 2. Design Principles

- Define the grain before designing fact tables.
- Use surrogate keys for dimensional relationships.
- Reuse conformed dimensions across business processes.
- Preserve historical changes where required.
- Separate transactional and snapshot fact tables.
- Avoid direct fact-to-fact joins.
- Support business intelligence and AI/ML workloads.
- Maintain traceability to enterprise source tables.

## 3. Enterprise Dimensional Bus Matrix

| Business Process | Date | Customer | Product | Channel | Location | Currency | Campaign |
|---|---|---|---|---|---|---|---|
| Sales | X | X | X | X | | X | |
| Inventory Snapshot | X | | X | | X | | |
| Order Fulfillment | X | X | X | X | | | |
| Shipment | X | X | X | X | X | | |
| Payment | X | X | | X | | X | |
| Marketing Engagement | X | X | | | | | X |
| Customer Activity | X | X | | | | | |

## 4. Conformed Dimensions

| Dimension | Business Key | Surrogate Key | SCD Type |
|---|---|---|---|
| DIM_DATE | Calendar Date | DATE_KEY | Static |
| DIM_CUSTOMER | CUSTOMER_ID | CUSTOMER_KEY | Type 2 |
| DIM_PRODUCT | PRODUCT_ID | PRODUCT_KEY | Type 2 |
| DIM_CHANNEL | CHANNEL_ID | CHANNEL_KEY | Type 1 |
| DIM_LOCATION | LOCATION_ID | LOCATION_KEY | Type 2 |
| DIM_CURRENCY | CURRENCY_CODE | CURRENCY_KEY | Type 1 |
| DIM_CAMPAIGN | CAMPAIGN_ID | CAMPAIGN_KEY | Type 1 |

### DIM_DATE

- DATE_KEY
- FULL_DATE
- DAY_OF_WEEK
- DAY_OF_MONTH
- MONTH_NUMBER
- MONTH_NAME
- QUARTER_NUMBER
- CALENDAR_YEAR
- WEEK_NUMBER
- IS_WEEKEND

### DIM_CUSTOMER

- CUSTOMER_KEY
- CUSTOMER_ID
- CUSTOMER_STATUS
- REGISTRATION_DATE
- EFFECTIVE_START_DATE
- EFFECTIVE_END_DATE
- IS_CURRENT

Sensitive customer attributes are excluded from the
general-purpose analytical dimension.

### DIM_PRODUCT

- PRODUCT_KEY
- PRODUCT_ID
- SKU
- PRODUCT_NAME
- CATEGORY_NAME
- PARENT_CATEGORY_NAME
- BRAND_NAME
- UNIT_OF_MEASURE
- PRODUCT_STATUS
- EFFECTIVE_START_DATE
- EFFECTIVE_END_DATE
- IS_CURRENT

### DIM_CHANNEL

- CHANNEL_KEY
- CHANNEL_ID
- CHANNEL_CODE
- CHANNEL_NAME
- CHANNEL_TYPE

### DIM_LOCATION

- LOCATION_KEY
- LOCATION_ID
- LOCATION_CODE
- LOCATION_NAME
- LOCATION_TYPE
- CITY
- STATE
- COUNTRY_CODE
- EFFECTIVE_START_DATE
- EFFECTIVE_END_DATE
- IS_CURRENT

### DIM_CURRENCY

- CURRENCY_KEY
- CURRENCY_CODE

### DIM_CAMPAIGN

- CAMPAIGN_KEY
- CAMPAIGN_ID
- CAMPAIGN_NAME
- CAMPAIGN_TYPE
- START_DATE
- END_DATE
- CAMPAIGN_STATUS

## 5. Sales Dimensional Model

### Fact Table: FACT_SALES

Fact Type: Transaction Fact

Grain: One record per enterprise sales order line.

### Star Schema

```mermaid
erDiagram
    DIM_DATE ||--o{ FACT_SALES : order_date
    DIM_CUSTOMER ||--o{ FACT_SALES : customer
    DIM_PRODUCT ||--o{ FACT_SALES : product
    DIM_CHANNEL ||--o{ FACT_SALES : channel
    DIM_CURRENCY ||--o{ FACT_SALES : currency

    FACT_SALES {
        number SALES_KEY PK
        number DATE_KEY FK
        number CUSTOMER_KEY FK
        number PRODUCT_KEY FK
        number CHANNEL_KEY FK
        number CURRENCY_KEY FK
        number ORDER_ID
        number ORDER_LINE_ID
        number QUANTITY
        decimal UNIT_PRICE
        decimal GROSS_AMOUNT
        decimal DISCOUNT_AMOUNT
        decimal NET_AMOUNT
        decimal TAX_AMOUNT
        decimal TOTAL_AMOUNT
    }
```

### Measures

| Measure | Calculation |
|---|---|
| Quantity | Ordered quantity |
| Gross Amount | Quantity x Unit Price |
| Discount Amount | Source discount amount |
| Net Amount | Gross Amount - Discount Amount |
| Tax Amount | Source tax amount |
| Total Amount | Net Amount + Tax Amount |

### Source Tables

- SALES.SALES_ORDER
- SALES.ORDER_LINE
- CUSTOMER.CUSTOMER
- PRODUCT.PRODUCT
- SALES.SALES_CHANNEL

ORDER_ID is retained as a degenerate dimension.
ORDER_LINE_ID identifies the source transaction grain.

Financial measures must not be aggregated across
different currencies without currency conversion.

Order status and cancellation rules must be applied
before reporting recognized sales or revenue.

## 6. Inventory Dimensional Model

### Fact Table: FACT_INVENTORY_SNAPSHOT

Fact Type: Periodic Snapshot Fact

Grain: One record per product, location and
daily snapshot date.

### Star Schema

```mermaid
erDiagram
    DIM_DATE ||--o{ FACT_INVENTORY_SNAPSHOT : snapshot_date
    DIM_PRODUCT ||--o{ FACT_INVENTORY_SNAPSHOT : product
    DIM_LOCATION ||--o{ FACT_INVENTORY_SNAPSHOT : location

    FACT_INVENTORY_SNAPSHOT {
        number INVENTORY_SNAPSHOT_KEY PK
        number DATE_KEY FK
        number PRODUCT_KEY FK
        number LOCATION_KEY FK
        decimal QUANTITY_ON_HAND
        decimal QUANTITY_RESERVED
        decimal QUANTITY_AVAILABLE
    }
```

### Measures

| Measure | Calculation |
|---|---|
| Quantity On Hand | Recorded stock quantity |
| Quantity Reserved | Reserved stock quantity |
| Quantity Available | On Hand - Reserved |

### Source Tables

- INVENTORY.INVENTORY
- INVENTORY.INVENTORY_SNAPSHOT
- INVENTORY.LOCATION
- PRODUCT.PRODUCT

Inventory quantities are semi-additive measures.

They can be aggregated across compatible products
and locations for the same snapshot date, but must
not be summed across multiple snapshot dates.

## 7. Order Fulfillment Dimensional Model

### Fact Table: FACT_FULFILLMENT

Fact Type: Accumulating Snapshot Fact

Grain: One record per sales order line.

The record is updated as the order line progresses
through its fulfillment lifecycle.

### Star Schema

```mermaid
erDiagram
    DIM_DATE ||--o{ FACT_FULFILLMENT : order_date
    DIM_DATE ||--o{ FACT_FULFILLMENT : first_shipment_date
    DIM_DATE ||--o{ FACT_FULFILLMENT : completion_date
    DIM_CUSTOMER ||--o{ FACT_FULFILLMENT : customer
    DIM_PRODUCT ||--o{ FACT_FULFILLMENT : product
    DIM_CHANNEL ||--o{ FACT_FULFILLMENT : channel

    FACT_FULFILLMENT {
        number FULFILLMENT_KEY PK
        number ORDER_DATE_KEY FK
        number FIRST_SHIPMENT_DATE_KEY FK
        number COMPLETION_DATE_KEY FK
        number CUSTOMER_KEY FK
        number PRODUCT_KEY FK
        number CHANNEL_KEY FK
        number ORDER_ID
        number ORDER_LINE_ID
        decimal ORDERED_QUANTITY
        decimal SHIPPED_QUANTITY
        decimal REMAINING_QUANTITY
        number FULFILLMENT_DAYS
    }
```

### Measures

- Ordered Quantity
- Cumulative Shipped Quantity
- Remaining Quantity
- Fulfillment Duration in Days

### Source Tables

- SALES.SALES_ORDER
- SALES.ORDER_LINE
- FULFILLMENT.SHIPMENT
- FULFILLMENT.SHIPMENT_LINE

Shipment quantities are aggregated to the order-line
grain before loading the fulfillment fact.

Completion date is populated when the required
quantity has been shipped.

Uncompleted milestones use a designated
not-yet-occurred date dimension member.

## 8. Shipment Dimensional Model

### Fact Table: FACT_SHIPMENT

Fact Type: Transaction Fact

Grain: One record per shipment line.

```mermaid
erDiagram
    DIM_DATE ||--o{ FACT_SHIPMENT : shipment_date
    DIM_DATE ||--o{ FACT_SHIPMENT : delivery_date
    DIM_CUSTOMER ||--o{ FACT_SHIPMENT : customer
    DIM_PRODUCT ||--o{ FACT_SHIPMENT : product
    DIM_CHANNEL ||--o{ FACT_SHIPMENT : channel
    DIM_LOCATION ||--o{ FACT_SHIPMENT : location

    FACT_SHIPMENT {
        number SHIPMENT_KEY PK
        number SHIPMENT_DATE_KEY FK
        number DELIVERY_DATE_KEY FK
        number CUSTOMER_KEY FK
        number PRODUCT_KEY FK
        number CHANNEL_KEY FK
        number LOCATION_KEY FK
        number SHIPMENT_ID
        number SHIPMENT_LINE_ID
        number ORDER_LINE_ID
        decimal SHIPPED_QUANTITY
        number DELIVERY_DAYS
    }
```

### Source Tables

- FULFILLMENT.SHIPMENT
- FULFILLMENT.SHIPMENT_LINE
- SALES.ORDER_LINE
- SALES.SALES_ORDER

This fact supports partial shipments and
product-level fulfillment analysis.

Delivery duration is calculated only when both
shipment and delivery timestamps are available.

## 9. Payment Dimensional Model

### Fact Table: FACT_PAYMENT

Fact Type: Transaction Fact

Grain: One record per payment transaction.

```mermaid
erDiagram
    DIM_DATE ||--o{ FACT_PAYMENT : payment_date
    DIM_CUSTOMER ||--o{ FACT_PAYMENT : customer
    DIM_CHANNEL ||--o{ FACT_PAYMENT : channel
    DIM_CURRENCY ||--o{ FACT_PAYMENT : currency

    FACT_PAYMENT {
        number PAYMENT_KEY PK
        number DATE_KEY FK
        number CUSTOMER_KEY FK
        number CHANNEL_KEY FK
        number CURRENCY_KEY FK
        number PAYMENT_ID
        number ORDER_ID
        string PAYMENT_METHOD
        string PAYMENT_STATUS
        decimal PAYMENT_AMOUNT
    }
```

### Source Tables

- FINANCE.PAYMENT
- SALES.SALES_ORDER

Payment reconciliation must consider payment
status, refunds and transaction currency.

Payment amounts must not be duplicated by joining
payment records directly to sales order lines.

## 10. Marketing Dimensional Model

### Fact Table: FACT_CAMPAIGN_ENGAGEMENT

Fact Type: Factless Fact

Grain: One record per customer campaign
engagement event.

```mermaid
erDiagram
    DIM_DATE ||--o{ FACT_CAMPAIGN_ENGAGEMENT : engagement_date
    DIM_CUSTOMER ||--o{ FACT_CAMPAIGN_ENGAGEMENT : customer
    DIM_CAMPAIGN ||--o{ FACT_CAMPAIGN_ENGAGEMENT : campaign

    FACT_CAMPAIGN_ENGAGEMENT {
        number ENGAGEMENT_KEY PK
        number DATE_KEY FK
        number CUSTOMER_KEY FK
        number CAMPAIGN_KEY FK
        number ENGAGEMENT_ID
        string ENGAGEMENT_TYPE
        string ENGAGEMENT_CHANNEL
        timestamp ENGAGEMENT_TIMESTAMP
    }
```

### Source Tables

- MARKETING.MARKETING_CAMPAIGN
- MARKETING.CAMPAIGN_ENGAGEMENT

Engagement metrics are derived by counting events
and distinct customers.

Campaign attribution and return on investment
require additional business rules and are not
assumed in this model.

## 11. Customer Activity Dimensional Model

### Fact Table: FACT_CUSTOMER_ACTIVITY

Fact Type: Factless Fact

Grain: One record per customer activity event.

```mermaid
erDiagram
    DIM_DATE ||--o{ FACT_CUSTOMER_ACTIVITY : activity_date
    DIM_CUSTOMER ||--o{ FACT_CUSTOMER_ACTIVITY : customer

    FACT_CUSTOMER_ACTIVITY {
        number ACTIVITY_KEY PK
        number DATE_KEY FK
        number CUSTOMER_KEY FK
        number ACTIVITY_ID
        string ACTIVITY_TYPE
        timestamp ACTIVITY_TIMESTAMP
        string SESSION_IDENTIFIER
    }
```

### Source Tables

- CUSTOMER.CUSTOMER_ACTIVITY
- CUSTOMER.CUSTOMER

This fact supports customer engagement analytics
and customer churn feature engineering.

## 12. Snowflake Schema Design

The primary analytical model uses denormalized
star schemas for simplicity and query performance.

A normalized product category hierarchy is
included as an alternative dimensional pattern.

```mermaid
erDiagram
    DIM_PRODUCT_CATEGORY ||--o{ DIM_PRODUCT_CATEGORY : parent_category
    DIM_PRODUCT_CATEGORY ||--o{ DIM_PRODUCT : categorizes
    DIM_PRODUCT ||--o{ FACT_SALES : product
    DIM_CUSTOMER ||--o{ FACT_SALES : customer
    DIM_DATE ||--o{ FACT_SALES : order_date

    DIM_PRODUCT_CATEGORY {
        number CATEGORY_KEY PK
        number CATEGORY_ID
        number PARENT_CATEGORY_KEY FK
        string CATEGORY_NAME
    }

    DIM_PRODUCT {
        number PRODUCT_KEY PK
        number PRODUCT_ID
        number CATEGORY_KEY FK
        string PRODUCT_NAME
        string BRAND_NAME
    }
```

### Star vs Snowflake Schema

| Characteristic | Star Schema | Snowflake Schema |
|---|---|---|
| Dimensions | Denormalized | Normalized |
| Query Complexity | Lower | Higher |
| Number of Joins | Fewer | More |
| Data Redundancy | Higher | Lower |
| Business Usability | Simpler | More Complex |

The snowflake schema is an illustrative alternative.
The initial physical implementation will use the
star schema approach.

## 13. Slowly Changing Dimensions

### SCD Type 1

Used when historical attribute values do not
need to be preserved.

Examples:

- Channel name correction
- Campaign name correction
- Descriptive attribute corrections

| Channel Key | Channel ID | Channel Name |
|---|---|---|
| 101 | 10 | Online Store |

The existing record is updated without creating
a new surrogate key.

### SCD Type 2

Used when historical attribute changes must
be preserved for accurate historical reporting.

Example: Product category change.

| Product Key | Product ID | Category | Start Date | End Date Exclusive | Current |
|---|---|---|---|---|---|
| 1001 | 501 | Electronics | 2025-01-01 | 2026-01-01 | N |
| 1002 | 501 | Accessories | 2026-01-01 | 9999-12-31 | Y |

The previous dimension record is expired and
a new record is created with a new surrogate key.

### SCD Type 2 Processing

```mermaid
flowchart TD
    A[Incoming Source Record] --> B{Business Key Exists?}
    B -->|No| C[Insert New Dimension Record]
    B -->|Yes| D{Tracked Attributes Changed?}
    D -->|No| E[Retain Existing Record]
    D -->|Yes| F[Expire Current Record]
    F --> G[Generate New Surrogate Key]
    G --> H[Insert New Current Record]
```

Historical fact records retain the dimension
surrogate key applicable at the event date.

Effective periods use an inclusive start date
and an exclusive end date.

The initial design assumes daily SCD granularity.
Intraday historical changes require timestamp-based
effective periods.

## 14. Surrogate Key Management

Surrogate keys are independent of source-system
business identifiers.

Snowflake sequences or identity columns may
be used to generate surrogate keys.

Reserved dimension members:

| Key | Meaning |
|---|---|
| -1 | Unknown |
| -2 | Not Applicable |
| -3 | Not Yet Occurred |

Guest customer orders use the Not Applicable
customer dimension member.

Unresolved customer identifiers use the Unknown
customer dimension member.

Late-arriving dimensions are resolved through
subsequent data loading and reconciliation.

## 15. Measure Classification

| Measure | Classification |
|---|---|
| Sales Quantity | Additive for compatible units |
| Gross Sales Amount | Additive within currency |
| Net Sales Amount | Additive within currency |
| Payment Amount | Additive within currency |
| Inventory On Hand | Semi-Additive |
| Inventory Reserved | Semi-Additive |
| Unit Price | Non-Additive |
| Fulfillment Duration | Non-Additive |
| Average Order Value | Non-Additive |
| Conversion Rate | Non-Additive |

Ratios and averages must be calculated from
their underlying measures at the required
reporting grain.

## 16. Data Quality Rules

- Validate fact grain uniqueness.
- Validate dimension surrogate key uniqueness.
- Validate fact-to-dimension referential integrity.
- Validate SCD Type 2 effective periods.
- Ensure one current record per SCD business key.
- Reconcile sales measures with source transactions.
- Reconcile inventory snapshots with source balances.
- Validate shipment quantities against ordered quantities.
- Prevent duplicate payment transactions.
- Validate currency consistency.
- Monitor unknown dimension member usage.
- Validate historical dimension key resolution.

## 17. AI and Machine Learning Enablement

### Customer Churn Prediction

Source analytical facts:

- FACT_SALES
- FACT_CUSTOMER_ACTIVITY
- FACT_CAMPAIGN_ENGAGEMENT

Potential features:

- Days since last purchase
- Purchase frequency
- Customer spending
- Customer activity frequency
- Campaign engagement frequency

### Inventory Demand Forecasting

Source analytical facts:

- FACT_SALES
- FACT_INVENTORY_SNAPSHOT
- FACT_SHIPMENT

Potential features:

- Historical product demand
- Daily and weekly sales trends
- Seasonal demand patterns
- Inventory availability
- Historical shipment quantities

Feature generation must use point-in-time
correct data to prevent training data leakage.

Location-level demand forecasting requires a
reliable mapping of demand to inventory locations.

## 18. Physical Implementation

Target Database: ENTERPRISE_DW

Target Schema: ANALYTICS

Planned SQL implementation:

- 05_create_analytics_tables.sql
- 06_load_synthetic_data.sql
- 07_data_quality_checks.sql
- 08_business_analytics_queries.sql
- 09_ml_feature_views.sql

## 19. Implementation Status

| Deliverable | Status |
|---|---|
| Dimensional Bus Matrix | Drafted |
| Conformed Dimensions | Drafted |
| Star Schema Models | Drafted |
| Snowflake Schema Example | Drafted |
| SCD Design | Drafted |
| Physical SQL Implementation | Pending |
| Synthetic Data Loading | Pending |
| Data Quality Validation | Pending |
| Business Intelligence Integration | Pending |
| AI/ML Integration | Pending |

## 20. Related Documents

- [Conceptual Data Model](conceptual-data-model.md)
- [Logical Data Model](logical-data-model.md)
- [Physical Data Model](physical-data-model.md)
- [Enterprise Architecture](../enterprise-architecture/)
- [SQL Implementation](../sql/)

---

This document represents a proposed enterprise
dimensional design. Implementation and validation
will be performed using synthetic data.
