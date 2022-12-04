--stg_legalpad_salesforce__timeentry.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
    -- Ids
    id as time_entry_id,
    owner_id,
    created_by_id,
    case_id_c,

    -- Strings
    name,
    details_c,
    stage_name_c,
    status_c,
    task_type_c,

    -- Numerics
    hours_c,

    -- Dates
    task_date_c,
    created_date
    from {{ source('salesforce_legalpad', 'time_entry_c') }}
    where is_deleted = false
    )
select
    *
from
    source