--stg_legalpad_salesforce__campaign.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- IDs
        ID as campaign_id,
        PARENT_ID as campaign_parentid,
        CREATED_BY_ID as campaign_createdbyid,
        LAST_MODIFIED_BY_ID as campaign_lastmodifiedbyid,
        OWNER_ID as campaign_owner_id,

        -- Strings
        NAME as campaign_name,
        TYPE as campaign_type,
        STATUS as campaign_status,
        DESCRIPTION,

        -- Numerics
        BUDGETED_COST,
        ACTUAL_COST,
        EXPECTED_REVENUE,
        EXPECTED_RESPONSE,
        NUMBER_SENT,
        LEAD_GOAL_C as lead_goal,
        NUMBER_OF_LEADS,
        NUMBER_OF_CONTACTS,
        NUMBER_OF_RESPONSES,
        NUMBER_OF_OPPORTUNITIES,
        AMOUNT_ALL_OPPORTUNITIES,
        AMOUNT_WON_OPPORTUNITIES,
        HIERARCHY_NUMBER_OF_LEADS,
        NUMBER_OF_CONVERTED_LEADS,
        NUMBER_OF_WON_OPPORTUNITIES,
        HIERARCHY_NUMBER_OF_CONTACTS,
        HIERARCHY_NUMBER_OF_OPPORTUNITIES,
        HIERARCHY_AMOUNT_ALL_OPPORTUNITIES,
        HIERARCHY_AMOUNT_WON_OPPORTUNITIES,
        HIERARCHY_NUMBER_OF_CONVERTED_LEADS,
        HIERARCHY_NUMBER_OF_WON_OPPORTUNITIES,

        -- Booleans
        IS_ACTIVE as is_active,

        -- Dates
        START_DATE as start_date,
        END_DATE as end_date,
        CREATED_DATE as created_date,
        LAST_VIEWED_DATE as last_viewed_date,
        SYSTEM_MODSTAMP as system_modstamp,
        LAST_ACTIVITY_DATE as last_activity_date,
        LAST_MODIFIED_DATE as last_modified_date
    from {{ source('salesforce_legalpad', 'campaign') }}
    where
        is_deleted = false
    )
select
    *
from
    source