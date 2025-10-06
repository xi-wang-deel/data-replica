-- stg_salesforce_legalpad__account.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['legalpad']
  )
}}

with source as (
    select
        -- ids
        id as account_id,
        parent_id as account_parentid,
        record_type_id as account_recordtypeid,
        owner_id as account_ownerid,
        created_by_id as account_createdbyid,
        master_record_id as account_masterrecordid,
        last_modified_by_id as account_lastmodifiedbyid,
        deel_salesforce_account_id_c as deel_salesforce_account_id,

        -- strings
        name as account_name,
        type as account_type,
        website as website,
        industry as industry,
        description as description,
        account_source as accountsource,

        -- numerics
        phone as phone,
        annual_revenue as annualrevenue,
        number_of_employees as numberofemployees,

        -- addresses
        billing_contact_name_c as billing_contact_name,
        billing_contact_email_c as billing_contact_email,
        billing_street as billing_street,
        billing_city as billing_city,
        billing_state as billing_state,
        billing_country as billing_country,
        billing_postal_code as billing_postal_code,
        shipping_street as shipping_street,
        shipping_city as shipping_city,
        shipping_state as shipping_state,
        shipping_country as shipping_country,
        shipping_postal_code as shipping_postal_code,

        -- dates
        created_date as createddate,
        last_viewed_date as lastvieweddate,
        system_modstamp as systemmodstamp,
        last_activity_date as lastactivitydate,
        last_modified_date as lastmodifieddate,
        _fivetran_synced as fivetran_synced

    from {{ source('salesforce_legalpad', 'account') }}
    where is_deleted = false
)

select *
from source
