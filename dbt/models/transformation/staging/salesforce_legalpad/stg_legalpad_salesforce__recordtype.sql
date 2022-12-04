-- stg_legalpad_salesforce__recordtype.sql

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
    ID as record_type_id,

    -- Strings
    name,
    developer_name,
    description,
    sobject_type,

    -- Booleans
    is_active,

    -- Dates
    created_date,
    last_modified_date
    from {{ source('salesforce_legalpad', 'record_type') }}
    where _fivetran_deleted = false
    )
select
    *
from
    source