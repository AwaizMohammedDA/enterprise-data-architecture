
-- =====================================================
-- Project: Enterprise Data Architecture
-- Script: 01_create_database_and_schemas.sql
-- Platform: Snowflake
-- Purpose: Initialize enterprise database and schemas
-- Version: 1.0
-- =====================================================

-- Create enterprise database
CREATE DATABASE IF NOT EXISTS ENTERPRISE_DW
    COMMENT = 'Enterprise Retail and E-Commerce Data Platform';

USE DATABASE ENTERPRISE_DW;

-- Core business domain schemas
CREATE SCHEMA IF NOT EXISTS CUSTOMER;
CREATE SCHEMA IF NOT EXISTS PRODUCT;
CREATE SCHEMA IF NOT EXISTS SUPPLY_CHAIN;
CREATE SCHEMA IF NOT EXISTS SALES;
CREATE SCHEMA IF NOT EXISTS INVENTORY;
CREATE SCHEMA IF NOT EXISTS FINANCE;
CREATE SCHEMA IF NOT EXISTS FULFILLMENT;
CREATE SCHEMA IF NOT EXISTS MARKETING;

-- Data governance and quality
CREATE SCHEMA IF NOT EXISTS GOVERNANCE;

-- Business intelligence and analytics
CREATE SCHEMA IF NOT EXISTS ANALYTICS;

-- Artificial intelligence and machine learning
CREATE SCHEMA IF NOT EXISTS AI_ML;

-- Verify database and schemas
SHOW SCHEMAS IN DATABASE ENTERPRISE_DW;

