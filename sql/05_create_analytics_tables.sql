
-- =====================================================
-- Project: Enterprise Data Architecture
-- Script: 05_create_analytics_tables.sql
-- Platform: Snowflake
-- Purpose: Implement enterprise dimensional data model
-- Dependencies: SQL scripts 01 through 04
-- Version: 1.0
-- =====================================================

USE DATABASE ENTERPRISE_DW;
USE SCHEMA ANALYTICS;

ALTER SESSION SET TIMEZONE = 'UTC';

-- =====================================================
-- SECTION 1: CONFORMED DIMENSIONS
-- =====================================================

-- -----------------------------------------------------
-- 01. DATE DIMENSION
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS DIM_DATE (
    DATE_KEY                NUMBER(8,0) NOT NULL,
    FULL_DATE               DATE,
    DAY_OF_WEEK             NUMBER(1,0),
    DAY_OF_MONTH            NUMBER(2,0),
    MONTH_NUMBER            NUMBER(2,0),
    MONTH_NAME              VARCHAR(20),
    QUARTER_NUMBER          NUMBER(1,0),
    CALENDAR_YEAR           NUMBER(4,0),
    WEEK_NUMBER             NUMBER(2,0),
    IS_WEEKEND              BOOLEAN,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_DIM_DATE
        PRIMARY KEY (DATE_KEY),

    CONSTRAINT UK_DIM_DATE
        UNIQUE (FULL_DATE)
)
COMMENT = 'Conformed calendar dimension supporting role-playing dates';


-- -----------------------------------------------------
-- 02. CUSTOMER DIMENSION - SCD TYPE 2
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS DIM_CUSTOMER (
    CUSTOMER_KEY            NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    CUSTOMER_ID             NUMBER(38,0),
    CUSTOMER_STATUS         VARCHAR(50),
    REGISTRATION_DATE       DATE,
    EFFECTIVE_START_DATE    DATE NOT NULL,
    EFFECTIVE_END_DATE      DATE NOT NULL DEFAULT '9999-12-31',
    IS_CURRENT              BOOLEAN NOT NULL DEFAULT TRUE,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_DIM_CUSTOMER
        PRIMARY KEY (CUSTOMER_KEY),

    CONSTRAINT UK_DIM_CUSTOMER_VERSION
        UNIQUE (CUSTOMER_ID, EFFECTIVE_START_DATE)
)
COMMENT = 'Historical customer dimension using SCD Type 2';


-- -----------------------------------------------------
-- 03. PRODUCT DIMENSION - SCD TYPE 2
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS DIM_PRODUCT (
    PRODUCT_KEY             NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    PRODUCT_ID              NUMBER(38,0),
    SKU                     VARCHAR(100),
    PRODUCT_NAME            VARCHAR(255),
    CATEGORY_NAME           VARCHAR(255),
    PARENT_CATEGORY_NAME    VARCHAR(255),
    BRAND_NAME              VARCHAR(255),
    UNIT_OF_MEASURE         VARCHAR(50),
    PRODUCT_STATUS          VARCHAR(50),
    EFFECTIVE_START_DATE    DATE NOT NULL,
    EFFECTIVE_END_DATE      DATE NOT NULL DEFAULT '9999-12-31',
    IS_CURRENT              BOOLEAN NOT NULL DEFAULT TRUE,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_DIM_PRODUCT
        PRIMARY KEY (PRODUCT_KEY),

    CONSTRAINT UK_DIM_PRODUCT_VERSION
        UNIQUE (PRODUCT_ID, EFFECTIVE_START_DATE)
)
COMMENT = 'Denormalized product dimension preserving historical changes';


-- -----------------------------------------------------
-- 04. SALES CHANNEL DIMENSION - SCD TYPE 1
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS DIM_CHANNEL (
    CHANNEL_KEY             NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    CHANNEL_ID              NUMBER(38,0),
    CHANNEL_CODE            VARCHAR(50),
    CHANNEL_NAME            VARCHAR(255),
    CHANNEL_TYPE            VARCHAR(50),

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_DIM_CHANNEL
        PRIMARY KEY (CHANNEL_KEY),

    CONSTRAINT UK_DIM_CHANNEL
        UNIQUE (CHANNEL_ID)
)
COMMENT = 'Conformed sales channel dimension using SCD Type 1';


-- -----------------------------------------------------
-- 05. LOCATION DIMENSION - SCD TYPE 2
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS DIM_LOCATION (
    LOCATION_KEY            NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    LOCATION_ID             NUMBER(38,0),
    LOCATION_CODE           VARCHAR(50),
    LOCATION_NAME           VARCHAR(255),
    LOCATION_TYPE           VARCHAR(50),
    CITY                    VARCHAR(100),
    STATE                   VARCHAR(100),
    COUNTRY_CODE            VARCHAR(3),
    EFFECTIVE_START_DATE    DATE NOT NULL,
    EFFECTIVE_END_DATE      DATE NOT NULL DEFAULT '9999-12-31',
    IS_CURRENT              BOOLEAN NOT NULL DEFAULT TRUE,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_DIM_LOCATION
        PRIMARY KEY (LOCATION_KEY),

    CONSTRAINT UK_DIM_LOCATION_VERSION
        UNIQUE (LOCATION_ID, EFFECTIVE_START_DATE)
)
COMMENT = 'Historical inventory and fulfillment location dimension';


-- -----------------------------------------------------
-- 06. CURRENCY DIMENSION
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS DIM_CURRENCY (
    CURRENCY_KEY            NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    CURRENCY_CODE           VARCHAR(3),

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_DIM_CURRENCY
        PRIMARY KEY (CURRENCY_KEY),

    CONSTRAINT UK_DIM_CURRENCY
        UNIQUE (CURRENCY_CODE)
)
COMMENT = 'Conformed transaction currency reference dimension';


-- -----------------------------------------------------
-- 07. CAMPAIGN DIMENSION - SCD TYPE 1
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS DIM_CAMPAIGN (
    CAMPAIGN_KEY            NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    CAMPAIGN_ID             NUMBER(38,0),
    CAMPAIGN_NAME           VARCHAR(255),
    CAMPAIGN_TYPE           VARCHAR(50),
    START_DATE              DATE,
    END_DATE                DATE,
    CAMPAIGN_STATUS         VARCHAR(50),

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_DIM_CAMPAIGN
        PRIMARY KEY (CAMPAIGN_KEY),

    CONSTRAINT UK_DIM_CAMPAIGN
        UNIQUE (CAMPAIGN_ID)
)
COMMENT = 'Marketing campaign dimension using SCD Type 1';


-- =====================================================
-- SECTION 2: FACT TABLES
-- =====================================================

-- -----------------------------------------------------
-- 08. SALES FACT
-- Type: Transaction Fact
-- Grain: One record per sales order line
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS FACT_SALES (
    SALES_KEY               NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    DATE_KEY                NUMBER(8,0) NOT NULL DEFAULT -1,
    CUSTOMER_KEY            NUMBER(38,0) NOT NULL DEFAULT -1,
    PRODUCT_KEY             NUMBER(38,0) NOT NULL DEFAULT -1,
    CHANNEL_KEY             NUMBER(38,0) NOT NULL DEFAULT -1,
    CURRENCY_KEY            NUMBER(38,0) NOT NULL DEFAULT -1,
    ORDER_ID                NUMBER(38,0) NOT NULL,
    ORDER_LINE_ID           NUMBER(38,0) NOT NULL,
    QUANTITY                NUMBER(18,4) NOT NULL,
    UNIT_PRICE              NUMBER(18,4) NOT NULL,
    GROSS_AMOUNT            NUMBER(18,2) NOT NULL,
    DISCOUNT_AMOUNT         NUMBER(18,2) NOT NULL DEFAULT 0,
    NET_AMOUNT              NUMBER(18,2) NOT NULL,
    TAX_AMOUNT              NUMBER(18,2) NOT NULL DEFAULT 0,
    TOTAL_AMOUNT            NUMBER(18,2) NOT NULL,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_FACT_SALES
        PRIMARY KEY (SALES_KEY),

    CONSTRAINT UK_FACT_SALES
        UNIQUE (ORDER_LINE_ID),

    CONSTRAINT FK_FS_DATE
        FOREIGN KEY (DATE_KEY)
        REFERENCES DIM_DATE (DATE_KEY),

    CONSTRAINT FK_FS_CUSTOMER
        FOREIGN KEY (CUSTOMER_KEY)
        REFERENCES DIM_CUSTOMER (CUSTOMER_KEY),

    CONSTRAINT FK_FS_PRODUCT
        FOREIGN KEY (PRODUCT_KEY)
        REFERENCES DIM_PRODUCT (PRODUCT_KEY),

    CONSTRAINT FK_FS_CHANNEL
        FOREIGN KEY (CHANNEL_KEY)
        REFERENCES DIM_CHANNEL (CHANNEL_KEY),

    CONSTRAINT FK_FS_CURRENCY
        FOREIGN KEY (CURRENCY_KEY)
        REFERENCES DIM_CURRENCY (CURRENCY_KEY)
)
COMMENT = 'Sales transaction fact at enterprise order-line grain';


-- -----------------------------------------------------
-- 09. INVENTORY SNAPSHOT FACT
-- Type: Periodic Snapshot Fact
-- Grain: Product, location and snapshot date
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS FACT_INVENTORY_SNAPSHOT (
    INVENTORY_SNAPSHOT_KEY  NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    DATE_KEY                NUMBER(8,0) NOT NULL DEFAULT -1,
    PRODUCT_KEY             NUMBER(38,0) NOT NULL DEFAULT -1,
    LOCATION_KEY            NUMBER(38,0) NOT NULL DEFAULT -1,
    SOURCE_SNAPSHOT_ID      NUMBER(38,0) NOT NULL,
    QUANTITY_ON_HAND        NUMBER(18,4) NOT NULL,
    QUANTITY_RESERVED       NUMBER(18,4) NOT NULL,
    QUANTITY_AVAILABLE      NUMBER(18,4) NOT NULL,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_FACT_INVENTORY
        PRIMARY KEY (INVENTORY_SNAPSHOT_KEY),

    CONSTRAINT UK_FACT_INVENTORY_SOURCE
        UNIQUE (SOURCE_SNAPSHOT_ID),

    CONSTRAINT FK_FI_DATE
        FOREIGN KEY (DATE_KEY)
        REFERENCES DIM_DATE (DATE_KEY),

    CONSTRAINT FK_FI_PRODUCT
        FOREIGN KEY (PRODUCT_KEY)
        REFERENCES DIM_PRODUCT (PRODUCT_KEY),

    CONSTRAINT FK_FI_LOCATION
        FOREIGN KEY (LOCATION_KEY)
        REFERENCES DIM_LOCATION (LOCATION_KEY)
)
COMMENT = 'Daily inventory balances supporting historical stock analysis';


-- -----------------------------------------------------
-- 10. ORDER FULFILLMENT FACT
-- Type: Accumulating Snapshot Fact
-- Grain: One record per sales order line
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS FACT_FULFILLMENT (
    FULFILLMENT_KEY         NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    ORDER_DATE_KEY          NUMBER(8,0) NOT NULL DEFAULT -1,
    FIRST_SHIPMENT_DATE_KEY NUMBER(8,0) NOT NULL DEFAULT -3,
    COMPLETION_DATE_KEY     NUMBER(8,0) NOT NULL DEFAULT -3,
    CUSTOMER_KEY            NUMBER(38,0) NOT NULL DEFAULT -1,
    PRODUCT_KEY             NUMBER(38,0) NOT NULL DEFAULT -1,
    CHANNEL_KEY             NUMBER(38,0) NOT NULL DEFAULT -1,
    ORDER_ID                NUMBER(38,0) NOT NULL,
    ORDER_LINE_ID           NUMBER(38,0) NOT NULL,
    ORDERED_QUANTITY        NUMBER(18,4) NOT NULL,
    SHIPPED_QUANTITY        NUMBER(18,4) NOT NULL DEFAULT 0,
    REMAINING_QUANTITY      NUMBER(18,4) NOT NULL,
    FULFILLMENT_DAYS        NUMBER(10,0),

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_FACT_FULFILLMENT
        PRIMARY KEY (FULFILLMENT_KEY),

    CONSTRAINT UK_FACT_FULFILLMENT
        UNIQUE (ORDER_LINE_ID),

    CONSTRAINT FK_FF_ORDER_DATE
        FOREIGN KEY (ORDER_DATE_KEY)
        REFERENCES DIM_DATE (DATE_KEY),

    CONSTRAINT FK_FF_FIRST_SHIP_DATE
        FOREIGN KEY (FIRST_SHIPMENT_DATE_KEY)
        REFERENCES DIM_DATE (DATE_KEY),

    CONSTRAINT FK_FF_COMPLETION_DATE
        FOREIGN KEY (COMPLETION_DATE_KEY)
        REFERENCES DIM_DATE (DATE_KEY),

    CONSTRAINT FK_FF_CUSTOMER
        FOREIGN KEY (CUSTOMER_KEY)
        REFERENCES DIM_CUSTOMER (CUSTOMER_KEY),

    CONSTRAINT FK_FF_PRODUCT
        FOREIGN KEY (PRODUCT_KEY)
        REFERENCES DIM_PRODUCT (PRODUCT_KEY),

    CONSTRAINT FK_FF_CHANNEL
        FOREIGN KEY (CHANNEL_KEY)
        REFERENCES DIM_CHANNEL (CHANNEL_KEY)
)
COMMENT = 'Accumulating order fulfillment lifecycle fact';


-- -----------------------------------------------------
-- 11. SHIPMENT FACT
-- Type: Transaction Fact
-- Grain: One record per shipment line
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS FACT_SHIPMENT (
    SHIPMENT_KEY            NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    SHIPMENT_DATE_KEY       NUMBER(8,0) NOT NULL DEFAULT -1,
    DELIVERY_DATE_KEY       NUMBER(8,0) NOT NULL DEFAULT -3,
    CUSTOMER_KEY            NUMBER(38,0) NOT NULL DEFAULT -1,
    PRODUCT_KEY             NUMBER(38,0) NOT NULL DEFAULT -1,
    CHANNEL_KEY             NUMBER(38,0) NOT NULL DEFAULT -1,
    LOCATION_KEY            NUMBER(38,0) NOT NULL DEFAULT -1,
    SHIPMENT_ID             NUMBER(38,0) NOT NULL,
    SHIPMENT_LINE_ID        NUMBER(38,0) NOT NULL,
    ORDER_LINE_ID           NUMBER(38,0) NOT NULL,
    SHIPPED_QUANTITY        NUMBER(18,4) NOT NULL,
    DELIVERY_DAYS           NUMBER(10,0),

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_FACT_SHIPMENT
        PRIMARY KEY (SHIPMENT_KEY),

    CONSTRAINT UK_FACT_SHIPMENT
        UNIQUE (SHIPMENT_LINE_ID),

    CONSTRAINT FK_FSH_SHIPMENT_DATE
        FOREIGN KEY (SHIPMENT_DATE_KEY)
        REFERENCES DIM_DATE (DATE_KEY),

    CONSTRAINT FK_FSH_DELIVERY_DATE
        FOREIGN KEY (DELIVERY_DATE_KEY)
        REFERENCES DIM_DATE (DATE_KEY),

    CONSTRAINT FK_FSH_CUSTOMER
        FOREIGN KEY (CUSTOMER_KEY)
        REFERENCES DIM_CUSTOMER (CUSTOMER_KEY),

    CONSTRAINT FK_FSH_PRODUCT
        FOREIGN KEY (PRODUCT_KEY)
        REFERENCES DIM_PRODUCT (PRODUCT_KEY),

    CONSTRAINT FK_FSH_CHANNEL
        FOREIGN KEY (CHANNEL_KEY)
        REFERENCES DIM_CHANNEL (CHANNEL_KEY),

    CONSTRAINT FK_FSH_LOCATION
        FOREIGN KEY (LOCATION_KEY)
        REFERENCES DIM_LOCATION (LOCATION_KEY)
)
COMMENT = 'Shipment transaction fact supporting partial fulfillment analysis';


-- -----------------------------------------------------
-- 12. PAYMENT FACT
-- Type: Transaction Fact
-- Grain: One record per payment transaction
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS FACT_PAYMENT (
    PAYMENT_KEY             NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    DATE_KEY                NUMBER(8,0) NOT NULL DEFAULT -1,
    CUSTOMER_KEY            NUMBER(38,0) NOT NULL DEFAULT -1,
    CHANNEL_KEY             NUMBER(38,0) NOT NULL DEFAULT -1,
    CURRENCY_KEY            NUMBER(38,0) NOT NULL DEFAULT -1,
    PAYMENT_ID              NUMBER(38,0) NOT NULL,
    ORDER_ID                NUMBER(38,0) NOT NULL,
    PAYMENT_METHOD          VARCHAR(50),
    PAYMENT_STATUS          VARCHAR(50),
    PAYMENT_AMOUNT          NUMBER(18,2) NOT NULL,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_FACT_PAYMENT
        PRIMARY KEY (PAYMENT_KEY),

    CONSTRAINT UK_FACT_PAYMENT
        UNIQUE (PAYMENT_ID),

    CONSTRAINT FK_FP_DATE
        FOREIGN KEY (DATE_KEY)
        REFERENCES DIM_DATE (DATE_KEY),

    CONSTRAINT FK_FP_CUSTOMER
        FOREIGN KEY (CUSTOMER_KEY)
        REFERENCES DIM_CUSTOMER (CUSTOMER_KEY),

    CONSTRAINT FK_FP_CHANNEL
        FOREIGN KEY (CHANNEL_KEY)
        REFERENCES DIM_CHANNEL (CHANNEL_KEY),

    CONSTRAINT FK_FP_CURRENCY
        FOREIGN KEY (CURRENCY_KEY)
        REFERENCES DIM_CURRENCY (CURRENCY_KEY)
)
COMMENT = 'Payment transaction fact supporting financial reconciliation';


-- -----------------------------------------------------
-- 13. CAMPAIGN ENGAGEMENT FACT
-- Type: Factless Fact
-- Grain: One record per campaign engagement event
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS FACT_CAMPAIGN_ENGAGEMENT (
    ENGAGEMENT_KEY          NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    DATE_KEY                NUMBER(8,0) NOT NULL DEFAULT -1,
    CUSTOMER_KEY            NUMBER(38,0) NOT NULL DEFAULT -1,
    CAMPAIGN_KEY            NUMBER(38,0) NOT NULL DEFAULT -1,
    ENGAGEMENT_ID           NUMBER(38,0) NOT NULL,
    ENGAGEMENT_TYPE         VARCHAR(50) NOT NULL,
    ENGAGEMENT_CHANNEL      VARCHAR(50),
    ENGAGEMENT_TIMESTAMP    TIMESTAMP_NTZ NOT NULL,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_FACT_CAMPAIGN_ENGAGEMENT
        PRIMARY KEY (ENGAGEMENT_KEY),

    CONSTRAINT UK_FACT_CAMPAIGN_ENGAGEMENT
        UNIQUE (ENGAGEMENT_ID),

    CONSTRAINT FK_FCE_DATE
        FOREIGN KEY (DATE_KEY)
        REFERENCES DIM_DATE (DATE_KEY),

    CONSTRAINT FK_FCE_CUSTOMER
        FOREIGN KEY (CUSTOMER_KEY)
        REFERENCES DIM_CUSTOMER (CUSTOMER_KEY),

    CONSTRAINT FK_FCE_CAMPAIGN
        FOREIGN KEY (CAMPAIGN_KEY)
        REFERENCES DIM_CAMPAIGN (CAMPAIGN_KEY)
)
COMMENT = 'Factless fact recording customer marketing engagement events';


-- -----------------------------------------------------
-- 14. CUSTOMER ACTIVITY FACT
-- Type: Factless Fact
-- Grain: One record per customer activity event
-- -----------------------------------------------------

CREATE TABLE IF NOT EXISTS FACT_CUSTOMER_ACTIVITY (
    ACTIVITY_KEY            NUMBER(38,0) AUTOINCREMENT START 1 INCREMENT 1,
    DATE_KEY                NUMBER(8,0) NOT NULL DEFAULT -1,
    CUSTOMER_KEY            NUMBER(38,0) NOT NULL DEFAULT -1,
    ACTIVITY_ID             NUMBER(38,0) NOT NULL,
    ACTIVITY_TYPE           VARCHAR(50) NOT NULL,
    ACTIVITY_TIMESTAMP      TIMESTAMP_NTZ NOT NULL,
    SESSION_IDENTIFIER      VARCHAR(100),

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_FACT_CUSTOMER_ACTIVITY
        PRIMARY KEY (ACTIVITY_KEY),

    CONSTRAINT UK_FACT_CUSTOMER_ACTIVITY
        UNIQUE (ACTIVITY_ID),

    CONSTRAINT FK_FCA_DATE
        FOREIGN KEY (DATE_KEY)
        REFERENCES DIM_DATE (DATE_KEY),

    CONSTRAINT FK_FCA_CUSTOMER
        FOREIGN KEY (CUSTOMER_KEY)
        REFERENCES DIM_CUSTOMER (CUSTOMER_KEY)
)
COMMENT = 'Factless customer activity fact supporting behavioral analytics';


-- =====================================================
-- SECTION 3: DEPLOYMENT VALIDATION
-- =====================================================

SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    TABLE_TYPE
FROM ENTERPRISE_DW.INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'ANALYTICS'
AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- Expected result: 14 tables in a clean ANALYTICS schema

SELECT
    CASE
        WHEN TABLE_NAME LIKE 'DIM_%' THEN 'DIMENSION'
        WHEN TABLE_NAME LIKE 'FACT_%' THEN 'FACT'
        ELSE 'OTHER'
    END AS MODEL_TYPE,
    COUNT(*) AS TABLE_COUNT
FROM ENTERPRISE_DW.INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'ANALYTICS'
AND TABLE_TYPE = 'BASE TABLE'
GROUP BY 1
ORDER BY 1;

-- Expected:
-- DIMENSION : 7
-- FACT      : 7


-- =====================================================
-- SECTION 4: IMPLEMENTATION NOTES
-- =====================================================

-- 1. Standard Snowflake tables are used.
-- 2. PK, FK and UNIQUE constraints are informational.
-- 3. Surrogate keys are generated using AUTOINCREMENT.
-- 4. Reserved dimension keys:
--      -1 = Unknown
--      -2 = Not Applicable
--      -3 = Not Yet Occurred
-- 5. Reserved members must be inserted before fact loading.
-- 6. SCD Type 2 applies to Customer, Product and Location.
-- 7. SCD Type 1 applies to Channel and Campaign.
-- 8. SCD processing is implemented through loading logic.
-- 9. Effective end dates are exclusive.
-- 10. Historical facts resolve dimensions as of event date.
-- 11. Inventory balances are semi-additive.
-- 12. Monetary measures are additive within currency.
-- 13. Fulfillment facts are updated as milestones occur.
-- 14. Factless facts support event-count analytics.
-- 15. Data quality scripts enforce logical business rules.
-- 16. DW_UPDATED_AT is maintained by loading processes.
-- 17. Inventory source snapshot ID supports traceability.
-- 18. Business-grain uniqueness is validated during loading.
-- 19. Guest orders use CUSTOMER_KEY = -2.
-- 20. Deployment and integration testing remain pending.

-- End of script
