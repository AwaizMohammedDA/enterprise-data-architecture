 
-- =====================================================
-- Project: Enterprise Data Architecture
-- Script: 02_create_master_tables.sql
-- Platform: Snowflake
-- Purpose: Create master and reference tables
-- Dependency: 01_create_database_and_schemas.sql
-- Version: 1.0
-- =====================================================

USE DATABASE ENTERPRISE_DW;

-- Standardize session timestamps to UTC
ALTER SESSION SET TIMEZONE = 'UTC';

-- =====================================================
-- 01. CUSTOMER
-- =====================================================

CREATE TABLE IF NOT EXISTS CUSTOMER.CUSTOMER (
    CUSTOMER_ID         NUMBER(38,0) NOT NULL,
    FIRST_NAME          VARCHAR(100),
    LAST_NAME           VARCHAR(100),
    EMAIL_ADDRESS       VARCHAR(255),
    PHONE_NUMBER        VARCHAR(50),
    REGISTRATION_DATE   DATE,
    CUSTOMER_STATUS     VARCHAR(50) NOT NULL,
    CREATED_AT          TIMESTAMP_NTZ,
    UPDATED_AT          TIMESTAMP_NTZ,

    DW_CREATED_AT       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID         VARCHAR(100),
    DW_SOURCE_SYSTEM    VARCHAR(50),

    CONSTRAINT PK_CUSTOMER
        PRIMARY KEY (CUSTOMER_ID)
)
COMMENT = 'Enterprise customer master containing integrated customer information';


-- =====================================================
-- 02. CUSTOMER ADDRESS
-- =====================================================

CREATE TABLE IF NOT EXISTS CUSTOMER.CUSTOMER_ADDRESS (
    ADDRESS_ID              NUMBER(38,0) NOT NULL,
    CUSTOMER_ID             NUMBER(38,0) NOT NULL,
    ADDRESS_TYPE            VARCHAR(50) NOT NULL,
    ADDRESS_LINE_1          VARCHAR(255) NOT NULL,
    ADDRESS_LINE_2          VARCHAR(255),
    CITY                    VARCHAR(100),
    STATE                   VARCHAR(100),
    POSTAL_CODE             VARCHAR(20),
    COUNTRY_CODE            VARCHAR(2) NOT NULL,
    EFFECTIVE_START_DATE    DATE NOT NULL,
    EFFECTIVE_END_DATE      DATE,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_CUSTOMER_ADDRESS
        PRIMARY KEY (ADDRESS_ID),

    CONSTRAINT FK_ADDRESS_CUSTOMER
        FOREIGN KEY (CUSTOMER_ID)
        REFERENCES CUSTOMER.CUSTOMER (CUSTOMER_ID)
)
COMMENT = 'Customer address information with effective dating';


-- =====================================================
-- 03. PRODUCT CATEGORY
-- =====================================================

CREATE TABLE IF NOT EXISTS PRODUCT.PRODUCT_CATEGORY (
    CATEGORY_ID             NUMBER(38,0) NOT NULL,
    PARENT_CATEGORY_ID      NUMBER(38,0),
    CATEGORY_CODE           VARCHAR(50) NOT NULL,
    CATEGORY_NAME           VARCHAR(255) NOT NULL,
    CATEGORY_DESCRIPTION    VARCHAR(2000),

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_PRODUCT_CATEGORY
        PRIMARY KEY (CATEGORY_ID),

    CONSTRAINT UK_CATEGORY_CODE
        UNIQUE (CATEGORY_CODE),

    CONSTRAINT FK_PARENT_CATEGORY
        FOREIGN KEY (PARENT_CATEGORY_ID)
        REFERENCES PRODUCT.PRODUCT_CATEGORY (CATEGORY_ID)
)
COMMENT = 'Enterprise product classification and category hierarchy';


-- =====================================================
-- 04. PRODUCT
-- =====================================================

CREATE TABLE IF NOT EXISTS PRODUCT.PRODUCT (
    PRODUCT_ID              NUMBER(38,0) NOT NULL,
    CATEGORY_ID             NUMBER(38,0) NOT NULL,
    SKU                     VARCHAR(50) NOT NULL,
    PRODUCT_NAME            VARCHAR(255) NOT NULL,
    PRODUCT_DESCRIPTION     VARCHAR(2000),
    BRAND_NAME              VARCHAR(255),
    UNIT_OF_MEASURE         VARCHAR(50),
    PRODUCT_STATUS          VARCHAR(50) NOT NULL,
    CREATED_AT              TIMESTAMP_NTZ,
    UPDATED_AT              TIMESTAMP_NTZ,

    DW_CREATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT           TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID             VARCHAR(100),
    DW_SOURCE_SYSTEM        VARCHAR(50),

    CONSTRAINT PK_PRODUCT
        PRIMARY KEY (PRODUCT_ID),

    CONSTRAINT UK_PRODUCT_SKU
        UNIQUE (SKU),

    CONSTRAINT FK_PRODUCT_CATEGORY
        FOREIGN KEY (CATEGORY_ID)
        REFERENCES PRODUCT.PRODUCT_CATEGORY (CATEGORY_ID)
)
COMMENT = 'Enterprise product master containing standardized product information';


-- =====================================================
-- 05. SUPPLIER
-- =====================================================

CREATE TABLE IF NOT EXISTS SUPPLY_CHAIN.SUPPLIER (
    SUPPLIER_ID         NUMBER(38,0) NOT NULL,
    SUPPLIER_CODE       VARCHAR(50) NOT NULL,
    SUPPLIER_NAME       VARCHAR(255) NOT NULL,
    COUNTRY_CODE        VARCHAR(2),
    SUPPLIER_STATUS     VARCHAR(50) NOT NULL,

    DW_CREATED_AT       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID         VARCHAR(100),
    DW_SOURCE_SYSTEM    VARCHAR(50),

    CONSTRAINT PK_SUPPLIER
        PRIMARY KEY (SUPPLIER_ID),

    CONSTRAINT UK_SUPPLIER_CODE
        UNIQUE (SUPPLIER_CODE)
)
COMMENT = 'Enterprise supplier master supporting procurement and sourcing';


-- =====================================================
-- 06. SALES CHANNEL
-- =====================================================

CREATE TABLE IF NOT EXISTS SALES.SALES_CHANNEL (
    CHANNEL_ID          NUMBER(38,0) NOT NULL,
    CHANNEL_CODE        VARCHAR(50) NOT NULL,
    CHANNEL_NAME        VARCHAR(255) NOT NULL,
    CHANNEL_TYPE        VARCHAR(50) NOT NULL,

    DW_CREATED_AT       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID         VARCHAR(100),
    DW_SOURCE_SYSTEM    VARCHAR(50),

    CONSTRAINT PK_SALES_CHANNEL
        PRIMARY KEY (CHANNEL_ID),

    CONSTRAINT UK_CHANNEL_CODE
        UNIQUE (CHANNEL_CODE)
)
COMMENT = 'Reference data for enterprise sales channels';


-- =====================================================
-- 07. LOCATION
-- =====================================================

CREATE TABLE IF NOT EXISTS INVENTORY.LOCATION (
    LOCATION_ID         NUMBER(38,0) NOT NULL,
    LOCATION_CODE       VARCHAR(50) NOT NULL,
    LOCATION_NAME       VARCHAR(255) NOT NULL,
    LOCATION_TYPE       VARCHAR(50) NOT NULL,
    CITY                VARCHAR(100),
    STATE               VARCHAR(100),
    COUNTRY_CODE        VARCHAR(2),

    DW_CREATED_AT       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_UPDATED_AT       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    DW_BATCH_ID         VARCHAR(100),
    DW_SOURCE_SYSTEM    VARCHAR(50),

    CONSTRAINT PK_LOCATION
        PRIMARY KEY (LOCATION_ID),

    CONSTRAINT UK_LOCATION_CODE
        UNIQUE (LOCATION_CODE)
)
COMMENT = 'Enterprise locations including stores and distribution centers';


-- =====================================================
-- DEPLOYMENT VALIDATION
-- =====================================================

SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    TABLE_TYPE
FROM ENTERPRISE_DW.INFORMATION_SCHEMA.TABLES
WHERE
    (TABLE_SCHEMA = 'CUSTOMER'
        AND TABLE_NAME IN ('CUSTOMER', 'CUSTOMER_ADDRESS'))
    OR
    (TABLE_SCHEMA = 'PRODUCT'
        AND TABLE_NAME IN ('PRODUCT', 'PRODUCT_CATEGORY'))
    OR
    (TABLE_SCHEMA = 'SUPPLY_CHAIN'
        AND TABLE_NAME = 'SUPPLIER')
    OR
    (TABLE_SCHEMA = 'SALES'
        AND TABLE_NAME = 'SALES_CHANNEL')
    OR
    (TABLE_SCHEMA = 'INVENTORY'
        AND TABLE_NAME = 'LOCATION')
ORDER BY TABLE_SCHEMA, TABLE_NAME;

-- Expected result: 7 tables

-- =====================================================
-- IMPLEMENTATION NOTES
-- =====================================================

-- 1. Snowflake standard tables are used.
-- 2. PK, FK and UNIQUE constraints are informational.
-- 3. NOT NULL constraints are enforced.
-- 4. Enterprise IDs are assigned by integration processes.
-- 5. Data quality scripts will validate key integrity.
-- 6. DW_UPDATED_AT must be maintained by loading processes.
-- 7. Source timestamps must be converted to UTC.
-- 8. Only synthetic data will be used in this project.

-- End of script

