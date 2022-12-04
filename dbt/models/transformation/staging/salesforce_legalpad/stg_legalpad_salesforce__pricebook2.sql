-- stg_legalpad_salesforce__pricebook2.sql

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
    ID as pricebook_id,
    created_by_id,
    last_modified_by_id,

    -- Strings
    name,
    description,

    -- Booleans
    is_active,
    is_archived,
    is_standard,

    -- Dates
    last_modified_date,
    created_date,
    system_modstamp,
    last_viewed_date,
    last_referenced_date
    from {{ source('salesforce_legalpad', 'pricebook_2') }}
    where is_deleted = false
    )
select
    *
from
    source