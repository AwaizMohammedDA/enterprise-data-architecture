
# Enterprise Conceptual Data Model (CDM)

## 1. Purpose

The Enterprise Conceptual Data Model establishes a common business-oriented representation of the core data entities and relationships across the retail and e-commerce enterprise.

The model provides a foundation for logical and physical data modeling, enterprise data integration, data governance, analytics, and AI/ML initiatives.

## 2. Related Documents

- [Business Requirements](../requirements/business-requirements.md)
- [High-Level Architecture](../enterprise-architecture/high-level-architecture.md)

## 3. Business Data Domains

| Domain | Business Purpose | Core Entities |
|---|---|---|
| Customer | Customer information and engagement | Customer |
| Product | Product catalog and classification | Product, Product Category |
| Sales | Order and transaction management | Sales Order, Order Line, Sales Channel |
| Inventory | Stock availability and distribution | Inventory, Location |
| Supply Chain | Supplier and product sourcing | Supplier |
| Finance | Payment and financial transactions | Payment |
| Fulfillment | Order delivery and distribution | Shipment |
| Marketing | Customer engagement and promotions | Marketing Campaign |

## 4. Conceptual Entity Relationship Diagram

```mermaid
erDiagram
    CUSTOMER o|--o{ SALES_ORDER : places
    SALES_CHANNEL ||--o{ SALES_ORDER : receives
    SALES_ORDER ||--|{ ORDER_LINE : contains
    PRODUCT ||--o{ ORDER_LINE : appears_in
    PRODUCT_CATEGORY ||--o{ PRODUCT : classifies
    SUPPLIER }o--o{ PRODUCT : supplies
    PRODUCT ||--o{ INVENTORY : tracked_in
    LOCATION ||--o{ INVENTORY : holds
    SALES_ORDER ||--o{ PAYMENT : receives
    SALES_ORDER ||--o{ SHIPMENT : fulfilled_by
    CUSTOMER }o--o{ MARKETING_CAMPAIGN : engages_with
```

## 5. Business Entity Definitions

| Entity | Business Definition |
|---|---|
| Customer | An individual or organization purchasing products or engaging with the enterprise |
| Product | A sellable item offered through enterprise sales channels |
| Product Category | A business classification used to organize products |
| Sales Order | A customer purchase transaction initiated through a sales channel |
| Order Line | An individual product and quantity associated with a sales order |
| Sales Channel | A platform or channel through which sales transactions occur |
| Supplier | An organization providing products to the enterprise |
| Inventory | The quantity and availability of a product at a specific location |
| Location | A physical or operational location holding inventory |
| Payment | A financial transaction associated with a sales order |
| Shipment | A fulfillment transaction associated with a sales order |
| Marketing Campaign | A planned marketing initiative targeting customer engagement |

## 6. Relationship Cardinalities

| Parent Entity | Related Entity | Cardinality | Business Rule |
|---|---|---|---|
| Customer | Sales Order | One-to-Many | A customer may place multiple orders; guest orders are permitted |
| Sales Channel | Sales Order | One-to-Many | Each order originates from one sales channel |
| Sales Order | Order Line | One-to-Many | Each submitted order contains at least one order line |
| Product | Order Line | One-to-Many | A product may appear in multiple order lines |
| Product Category | Product | One-to-Many | Each product belongs to one primary category |
| Supplier | Product | Many-to-Many | Multiple suppliers may supply the same product |
| Product | Inventory | One-to-Many | A product may be stocked at multiple locations |
| Location | Inventory | One-to-Many | A location may hold multiple products |
| Sales Order | Payment | One-to-Many | An order may have multiple payment transactions |
| Sales Order | Shipment | One-to-Many | An order may be fulfilled through multiple shipments |
| Customer | Marketing Campaign | Many-to-Many | Customers may engage with multiple campaigns |

## 7. Enterprise Business Rules

- BR-001: Each registered customer must have a unique enterprise customer identifier.
- BR-002: Each product must have a unique enterprise product identifier.
- BR-003: Each submitted sales order must contain at least one order line.
- BR-004: Every order line must reference a valid product.
- BR-005: Current inventory must be uniquely identifiable by product and location.
- BR-006: Products may be sourced from multiple suppliers.
- BR-007: Sales orders may support split payments and partial shipments.
- BR-008: Customer information must be protected according to privacy and security requirements.
- BR-009: Enterprise identifiers must support integration across source systems.
- BR-010: Guest sales transactions must be supported without requiring a registered customer.
- BR-011: Financial and inventory transactions must support reconciliation and auditability.

## 8. Master Data and Transactional Data

| Data Classification | Entities |
|---|---|
| Master Data | Customer, Product, Supplier, Location |
| Reference Data | Product Category, Sales Channel |
| Transactional Data | Sales Order, Order Line, Payment, Shipment |
| Operational State Data | Inventory |
| Marketing Data | Marketing Campaign |

## 9. AI and Machine Learning Enablement

### 9.1 Customer Churn Prediction

Core entities:

- Customer
- Sales Order
- Order Line
- Marketing Campaign

Potential derived features:

- Purchase frequency
- Days since last purchase
- Average order value
- Customer lifetime value
- Campaign engagement frequency

Additional requirements:

- Customer activity history
- Campaign interaction events
- Defined churn observation and prediction windows

### 9.2 Inventory Demand Forecasting

Core entities:

- Product
- Inventory
- Location
- Sales Order
- Order Line

Potential derived features:

- Historical sales volume
- Inventory turnover
- Seasonal demand
- Product availability
- Sales trends by location

Additional requirements:

- Historical inventory snapshots
- Sales fulfillment location
- Promotion and calendar data

### 9.3 AI-Powered Business Data Assistant

The conceptual model provides business context for a governed AI-powered data assistant.

The solution will leverage:

- Business entity definitions
- Business glossary
- Enterprise data relationships
- Data catalog metadata
- Approved business documentation
- Governed business metrics

Retrieval-Augmented Generation will support metadata and business knowledge discovery. Structured analytical questions will use an authorized query layer.

## 10. Data Governance Considerations

| Domain | Proposed Data Owner | Key Governance Requirement |
|---|---|---|
| Customer | Customer Operations | Privacy and customer identity |
| Product | Merchandising | Product standardization |
| Sales | Sales Operations | Transaction completeness |
| Inventory | Supply Chain | Inventory accuracy |
| Supplier | Procurement | Supplier master data quality |
| Finance | Finance | Payment reconciliation |
| Fulfillment | Logistics | Shipment traceability |
| Marketing | Marketing Operations | Consent and engagement tracking |

## 11. Design Assumptions

- The enterprise operates multiple sales channels.
- Guest and registered customer transactions are supported.
- Products have one primary category.
- Inventory is managed across multiple locations.
- Orders may have multiple payments and shipments.
- Enterprise identifiers will reconcile source-system identifiers.
- Synthetic data will be used for portfolio implementation.
- Returns, refunds, promotions and detailed accounting are deferred to subsequent model extensions.

## 12. Next Steps

The Logical Data Model will extend this conceptual model by defining:

- Entity attributes
- Primary and foreign keys
- Business keys
- Associative entities
- Normalization
- Data integrity constraints
- Historical data management
- AI/ML data requirements

## 13. Document Status

Version: 1.0

Status: Proposed conceptual design

Validation: Pending business requirements traceability and logical model review.

