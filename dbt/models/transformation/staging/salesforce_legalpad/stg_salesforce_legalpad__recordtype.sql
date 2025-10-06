-- stg_salesforce_legalpad__recordtype.sql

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
        id as record_type_id,

        -- strings
        name,
        developer_name,
        description,
        sobject_type,

        -- booleans
        is_active,

        -- dates
        created_date,
        last_modified_date
    from {{ source('salesforce_legalpad', 'record_type') }}
    where _fivetran_deleted = false
    )

select *
from source
