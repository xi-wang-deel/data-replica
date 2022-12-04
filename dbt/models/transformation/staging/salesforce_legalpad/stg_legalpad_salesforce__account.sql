-- stg_legalpad_salesforce__account.sql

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
        ID as account_id,
        PARENT_ID as account_parentid,
        RECORD_TYPE_ID as account_recordtypeid,
        OWNER_ID as account_ownerid,
        CREATED_BY_ID as account_createdbyid,
        MASTER_RECORD_ID as account_masterrecordid,
        LAST_MODIFIED_BY_ID as account_lastmodifiedbyid,

        -- Strings
        NAME as account_name,
        TYPE as account_type,
        WEBSITE as website,
        INDUSTRY as industry,
        DESCRIPTION as description,
        ACCOUNT_SOURCE as accountsource,

        -- Numerics
        PHONE as phone,
        ANNUAL_REVENUE as annualrevenue,
        NUMBER_OF_EMPLOYEES as numberofemployees,

        -- Addresses
        BILLING_CONTACT_NAME_C as billing_contact_name,
        BILLING_CONTACT_EMAIL_C as billing_contact_email,
        BILLING_STREET as billing_street,
        BILLING_CITY as billing_city,
        BILLING_STATE as billing_state,
        BILLING_COUNTRY as billing_country,
        BILLING_POSTAL_CODE as billing_postal_code,
        SHIPPING_STREET as shipping_street,
        SHIPPING_CITY as shipping_city,
        SHIPPING_STATE as shipping_state,
        SHIPPING_COUNTRY as shipping_country,
        SHIPPING_POSTAL_CODE as shipping_postal_code,

        -- Dates
        CREATED_DATE as createddate,
        LAST_VIEWED_DATE as lastvieweddate,
        SYSTEM_MODSTAMP as systemmodstamp,
        LAST_ACTIVITY_DATE as lastactivitydate,
        LAST_MODIFIED_DATE as lastmodifieddate,
        _FIVETRAN_SYNCED as fivetran_synced

    from {{ source('salesforce_legalpad', 'account') }}
    where IS_DELETED = false
    )
select
    *
from
    source