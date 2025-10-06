-- Snowflake Reader Account Setup Script
-- Prerequisites:
-- 1. You have received your reader account credentials from Deel
-- 2. You know the Deel account identifier
-- 3. You know the share names you need to access

-- Step 1: Log in as ACCOUNTADMIN
USE ROLE ACCOUNTADMIN;

-- Step 2: Create a custom role for data consumers (optional but recommended)
CREATE ROLE IF NOT EXISTS DATA_CONSUMER_ROLE;
GRANT ROLE DATA_CONSUMER_ROLE TO ROLE SYSADMIN;

-- Step 3: Create users (modify as needed)
-- Example creating a data analyst user
CREATE USER IF NOT EXISTS data_consumer_user
    PASSWORD = 'REPLACE_WITH_SECURE_PASSWORD'
    DEFAULT_ROLE = DATA_CONSUMER_ROLE
    MUST_CHANGE_PASSWORD = TRUE;

GRANT ROLE DATA_CONSUMER_ROLE TO USER data_consumer_user;

-- Step 4: Create a resource monitor to control costs (optional but recommended)
CREATE OR REPLACE RESOURCE MONITOR data_share_monitor
    WITH
    CREDIT_QUOTA = 100 -- Adjust based on your needs
    FREQUENCY = MONTHLY
    START_TIMESTAMP = IMMEDIATELY
    NOTIFY_USERS = (user_name) -- Update user_name to notify who you want
    TRIGGERS
    ON 75 PERCENT DO NOTIFY
    ON 90 PERCENT DO NOTIFY
    ON 100 PERCENT DO SUSPEND;

-- Step 5: Create a virtual warehouse for querying shared data
CREATE OR REPLACE WAREHOUSE data_share_warehouse
    WITH
    WAREHOUSE_SIZE = 'XS' -- Adjust based on your needs. XS is good for 90% of use cases.
    AUTO_SUSPEND = 60 -- Suspends after 1 minute of inactivity
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE;

-- Associate resource monitor with warehouse
ALTER WAREHOUSE data_share_warehouse SET RESOURCE_MONITOR = data_share_monitor;

-- Step 6: Create databases from shares
-- Run this command to see available shares, and the correct identifier information for that share for the next step
SHOW SHARES;
-- Replace 'PROVIDER_ACCOUNT' and 'SHARE_NAME' with actual values
CREATE OR REPLACE DATABASE deel_shared_database
    FROM SHARE PROVIDER_ACCOUNT.SHARE_NAME;

-- Step 7: Grant necessary privileges
-- Optional: If you want to use the Deel provided direct privileges
GRANT IMPORTED PRIVILEGES ON DATABASE deel_shared_database TO ROLE DATA_CONSUMER_ROLE;
GRANT USAGE ON WAREHOUSE data_share_warehouse TO ROLE DATA_CONSUMER_ROLE;

-- Example query to validate setup
SELECT CURRENT_ROLE(), CURRENT_WAREHOUSE(), CURRENT_DATABASE();

-- Step 8: Create sample views for easier data access (optional)
-- Example creating a consolidated view (modify based on actual shared tables)
CREATE OR REPLACE VIEW deel_shared_database.public.consolidated_data AS
SELECT *
FROM deel_shared_database.public.source_table;

-- Verification queries
SHOW DATABASES;
SHOW SHARES;
SHOW WAREHOUSES;
SHOW RESOURCE MONITORS;
SHOW USERS;
SHOW ROLES;
