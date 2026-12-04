
-- =====================================================
-- Project: Enterprise Data Architecture
-- Script: 03_create_transaction_tables.sql
-- Platform: Snowflake
-- Purpose: Create transactional and historical tables
-- Dependencies:
--   01_create_database_and_schemas.sql
--   02_create_master_tables.sql
-- Version: 1.0
-- =====================================================

USE DATABASE ENTERPRISE_DW;

ALTER SESSION SET TIMEZONE = 'UTC';

-- =====================================================
-- 01. SALES ORDER
-- =====================================================

CREATE TABLE IF NOT EXISTS SALES.SALES_ORDER (
    ORDER_ID                NUMBER(38,0) NOT NULL,
    CUSTOMER_ID             NUMBER(38,0),
    CHANNEL_ID              NUMBER(38,0) NOT NULL,
    SOURCE_SYSTEM_CODE      VARCHAR(50) NOT NULL,
    SOURCE_ORDER_ID         VARCHAR(100) NOT NULL,
    ORDER_TIMESTAMP         TIMESTAMP_NTZ NOT NULL,
    ORDER_STATUS            VARCHAR(50) NOT NULL,
    CURRENCY_CODE           VARCHAR(3) NOT NULL,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_SALES_ORDER
        PRIMARY KEY (ORDER_ID),

    CONSTRAINT UK_SOURCE_ORDER
        UNIQUE (SOURCE_SYSTEM_CODE, SOURCE_ORDER_ID),

    CONSTRAINT FK_ORDER_CUSTOMER
        FOREIGN KEY (CUSTOMER_ID)
        REFERENCES CUSTOMER.CUSTOMER (CUSTOMER_ID),

    CONSTRAINT FK_ORDER_CHANNEL
        FOREIGN KEY (CHANNEL_ID)
        REFERENCES SALES.SALES_CHANNEL (CHANNEL_ID)
)
COMMENT = 'Enterprise sales order transactions across multiple channels';


-- =====================================================
-- 02. ORDER LINE
-- =====================================================

CREATE TABLE IF NOT EXISTS SALES.ORDER_LINE (
    ORDER_LINE_ID           NUMBER(38,0) NOT NULL,
    ORDER_ID                NUMBER(38,0) NOT NULL,
    PRODUCT_ID              NUMBER(38,0) NOT NULL,
    LINE_NUMBER             NUMBER(10,0) NOT NULL,
    QUANTITY                NUMBER(18,4) NOT NULL,
    UNIT_PRICE              NUMBER(18,4) NOT NULL,
    DISCOUNT_AMOUNT         NUMBER(18,2) NOT NULL DEFAULT 0,
    TAX_AMOUNT              NUMBER(18,2) NOT NULL DEFAULT 0,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_ORDER_LINE
        PRIMARY KEY (ORDER_LINE_ID),

    CONSTRAINT UK_ORDER_LINE
        UNIQUE (ORDER_ID, LINE_NUMBER),

    CONSTRAINT FK_LINE_ORDER
        FOREIGN KEY (ORDER_ID)
        REFERENCES SALES.SALES_ORDER (ORDER_ID),

    CONSTRAINT FK_LINE_PRODUCT
        FOREIGN KEY (PRODUCT_ID)
        REFERENCES PRODUCT.PRODUCT (PRODUCT_ID)
)
COMMENT = 'Product-level sales transaction details';


-- =====================================================
-- 03. INVENTORY
-- =====================================================

CREATE TABLE IF NOT EXISTS INVENTORY.INVENTORY (
    INVENTORY_ID            NUMBER(38,0) NOT NULL,
    PRODUCT_ID              NUMBER(38,0) NOT NULL,
    LOCATION_ID             NUMBER(38,0) NOT NULL,
    QUANTITY_ON_HAND        NUMBER(18,4) NOT NULL DEFAULT 0,
    QUANTITY_RESERVED       NUMBER(18,4) NOT NULL DEFAULT 0,
    LAST_UPDATED_AT         TIMESTAMP_NTZ NOT NULL,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_INVENTORY
        PRIMARY KEY (INVENTORY_ID),

    CONSTRAINT UK_PRODUCT_LOCATION
        UNIQUE (PRODUCT_ID, LOCATION_ID),

    CONSTRAINT FK_INVENTORY_PRODUCT
        FOREIGN KEY (PRODUCT_ID)
        REFERENCES PRODUCT.PRODUCT (PRODUCT_ID),

    CONSTRAINT FK_INVENTORY_LOCATION
        FOREIGN KEY (LOCATION_ID)
        REFERENCES INVENTORY.LOCATION (LOCATION_ID)
)
COMMENT = 'Current inventory position by product and location';


-- =====================================================
-- 04. INVENTORY SNAPSHOT
-- =====================================================

CREATE TABLE IF NOT EXISTS INVENTORY.INVENTORY_SNAPSHOT (
    SNAPSHOT_ID             NUMBER(38,0) NOT NULL,
    INVENTORY_ID            NUMBER(38,0) NOT NULL,
    SNAPSHOT_DATE           DATE NOT NULL,
    QUANTITY_ON_HAND        NUMBER(18,4) NOT NULL,
    QUANTITY_RESERVED       NUMBER(18,4) NOT NULL,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_INVENTORY_SNAPSHOT
        PRIMARY KEY (SNAPSHOT_ID),

    CONSTRAINT UK_INVENTORY_SNAPSHOT
        UNIQUE (INVENTORY_ID, SNAPSHOT_DATE),

    CONSTRAINT FK_SNAPSHOT_INVENTORY
        FOREIGN KEY (INVENTORY_ID)
        REFERENCES INVENTORY.INVENTORY (INVENTORY_ID)
)
COMMENT = 'Daily historical inventory snapshots for analytics and forecasting';


-- =====================================================
-- 05. INVENTORY MOVEMENT
-- =====================================================

CREATE TABLE IF NOT EXISTS INVENTORY.INVENTORY_MOVEMENT (
    MOVEMENT_ID             NUMBER(38,0) NOT NULL,
    INVENTORY_ID            NUMBER(38,0) NOT NULL,
    MOVEMENT_TYPE           VARCHAR(50) NOT NULL,
    QUANTITY_CHANGE         NUMBER(18,4) NOT NULL,
    MOVEMENT_TIMESTAMP      TIMESTAMP_NTZ NOT NULL,
    REFERENCE_NUMBER        VARCHAR(100),

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_INVENTORY_MOVEMENT
        PRIMARY KEY (MOVEMENT_ID),

    CONSTRAINT FK_MOVEMENT_INVENTORY
        FOREIGN KEY (INVENTORY_ID)
        REFERENCES INVENTORY.INVENTORY (INVENTORY_ID)
)
COMMENT = 'Historical inventory receipts, issues, transfers and adjustments';


-- =====================================================
-- 06. PAYMENT
-- =====================================================

CREATE TABLE IF NOT EXISTS FINANCE.PAYMENT (
    PAYMENT_ID              NUMBER(38,0) NOT NULL,
    ORDER_ID                NUMBER(38,0) NOT NULL,
    PAYMENT_TIMESTAMP       TIMESTAMP_NTZ NOT NULL,
    PAYMENT_METHOD          VARCHAR(50) NOT NULL,
    PAYMENT_AMOUNT          NUMBER(18,2) NOT NULL,
    CURRENCY_CODE           VARCHAR(3) NOT NULL,
    PAYMENT_STATUS          VARCHAR(50) NOT NULL,
    PAYMENT_REFERENCE       VARCHAR(255),

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_PAYMENT
        PRIMARY KEY (PAYMENT_ID),

    CONSTRAINT FK_PAYMENT_ORDER
        FOREIGN KEY (ORDER_ID)
        REFERENCES SALES.SALES_ORDER (ORDER_ID)
)
COMMENT = 'Payment transactions supporting order reconciliation';


-- =====================================================
-- 07. SHIPMENT
-- =====================================================

CREATE TABLE IF NOT EXISTS FULFILLMENT.SHIPMENT (
    SHIPMENT_ID             NUMBER(38,0) NOT NULL,
    ORDER_ID                NUMBER(38,0) NOT NULL,
    LOCATION_ID             NUMBER(38,0) NOT NULL,
    SHIPMENT_TIMESTAMP      TIMESTAMP_NTZ,
    CARRIER_NAME            VARCHAR(255),
    TRACKING_NUMBER         VARCHAR(100),
    SHIPMENT_STATUS         VARCHAR(50) NOT NULL,
    DELIVERY_TIMESTAMP      TIMESTAMP_NTZ,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_SHIPMENT
        PRIMARY KEY (SHIPMENT_ID),

    CONSTRAINT FK_SHIPMENT_ORDER
        FOREIGN KEY (ORDER_ID)
        REFERENCES SALES.SALES_ORDER (ORDER_ID),

    CONSTRAINT FK_SHIPMENT_LOCATION
        FOREIGN KEY (LOCATION_ID)
        REFERENCES INVENTORY.LOCATION (LOCATION_ID)
)
COMMENT = 'Order fulfillment and shipment tracking information';


-- =====================================================
-- 08. CUSTOMER ACTIVITY
-- =====================================================

CREATE TABLE IF NOT EXISTS CUSTOMER.CUSTOMER_ACTIVITY (
    ACTIVITY_ID             NUMBER(38,0) NOT NULL,
    CUSTOMER_ID             NUMBER(38,0) NOT NULL,
    ACTIVITY_TYPE           VARCHAR(50) NOT NULL,
    ACTIVITY_TIMESTAMP      TIMESTAMP_NTZ NOT NULL,
    SOURCE_SYSTEM_CODE      VARCHAR(50) NOT NULL,
    SESSION_IDENTIFIER      VARCHAR(100),

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_CUSTOMER_ACTIVITY
        PRIMARY KEY (ACTIVITY_ID),

    CONSTRAINT FK_ACTIVITY_CUSTOMER
        FOREIGN KEY (CUSTOMER_ID)
        REFERENCES CUSTOMER.CUSTOMER (CUSTOMER_ID)
)
COMMENT = 'Customer behavioral events supporting analytics and machine learning';


-- =====================================================
-- 09. MARKETING CAMPAIGN
-- =====================================================

CREATE TABLE IF NOT EXISTS MARKETING.MARKETING_CAMPAIGN (
    CAMPAIGN_ID             NUMBER(38,0) NOT NULL,
    CAMPAIGN_NAME           VARCHAR(255) NOT NULL,
    CAMPAIGN_TYPE           VARCHAR(50) NOT NULL,
    START_DATE              DATE NOT NULL,
    END_DATE                DATE,
    CAMPAIGN_BUDGET         NUMBER(18,2),
    CURRENCY_CODE           VARCHAR(3),
    CAMPAIGN_STATUS         VARCHAR(50) NOT NULL,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_MARKETING_CAMPAIGN
        PRIMARY KEY (CAMPAIGN_ID)
)
COMMENT = 'Enterprise marketing campaign information';


-- =====================================================
-- 10. CAMPAIGN ENGAGEMENT
-- =====================================================

CREATE TABLE IF NOT EXISTS MARKETING.CAMPAIGN_ENGAGEMENT (
    ENGAGEMENT_ID           NUMBER(38,0) NOT NULL,
    CAMPAIGN_ID             NUMBER(38,0) NOT NULL,
    CUSTOMER_ID             NUMBER(38,0) NOT NULL,
    ENGAGEMENT_TYPE         VARCHAR(50) NOT NULL,
    ENGAGEMENT_TIMESTAMP    TIMESTAMP_NTZ NOT NULL,
    ENGAGEMENT_CHANNEL      VARCHAR(50),

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_CAMPAIGN_ENGAGEMENT
        PRIMARY KEY (ENGAGEMENT_ID),

    CONSTRAINT FK_ENGAGEMENT_CAMPAIGN
        FOREIGN KEY (CAMPAIGN_ID)
        REFERENCES MARKETING.MARKETING_CAMPAIGN (CAMPAIGN_ID),

    CONSTRAINT FK_ENGAGEMENT_CUSTOMER
        FOREIGN KEY (CUSTOMER_ID)
        REFERENCES CUSTOMER.CUSTOMER (CUSTOMER_ID)
)
COMMENT = 'Customer interactions with enterprise marketing campaigns';


-- =====================================================
-- DEPLOYMENT VALIDATION
-- =====================================================

SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    TABLE_TYPE
FROM ENTERPRISE_DW.INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
AND (
    (TABLE_SCHEMA = 'SALES'
        AND TABLE_NAME IN ('SALES_ORDER', 'ORDER_LINE'))
    OR
    (TABLE_SCHEMA = 'INVENTORY'
        AND TABLE_NAME IN (
            'INVENTORY',
            'INVENTORY_SNAPSHOT',
            'INVENTORY_MOVEMENT'))
    OR
    (TABLE_SCHEMA = 'FINANCE'
        AND TABLE_NAME = 'PAYMENT')
    OR
    (TABLE_SCHEMA = 'FULFILLMENT'
        AND TABLE_NAME = 'SHIPMENT')
    OR
    (TABLE_SCHEMA = 'CUSTOMER'
        AND TABLE_NAME = 'CUSTOMER_ACTIVITY')
    OR
    (TABLE_SCHEMA = 'MARKETING'
        AND TABLE_NAME IN (
            'MARKETING_CAMPAIGN',
            'CAMPAIGN_ENGAGEMENT'))
)
ORDER BY TABLE_SCHEMA, TABLE_NAME;

-- Expected result: 10 tables


-- =====================================================
-- IMPLEMENTATION NOTES
-- =====================================================

-- 1. Standard Snowflake tables are used.
-- 2. PK, FK and UNIQUE constraints are informational.
-- 3. Guest orders permit NULL customer identifiers.
-- 4. Historical transaction prices are preserved.
-- 5. Inventory movements contain signed quantities.
-- 6. Inventory snapshots support daily historical analysis.
-- 7. Payment card numbers and security codes are excluded.
-- 8. Customer activity supports churn feature engineering.
-- 9. Shipment line details will be implemented in script 04.
-- 10. Business rules will be validated through DQ scripts.
-- 11. DW_UPDATED_AT is maintained by loading processes.
-- 12. All source timestamps must be standardized to UTC.

-- End of script
