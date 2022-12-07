--stg_salesforce_legalpad__timeentry.sql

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
        id as time_entry_id,
        owner_id,
        created_by_id,
        case_id_c,

        -- strings
        name,
        details_c,
        stage_name_c,
        status_c,
        task_type_c,

        -- numerics
        hours_c,

        -- dates
        task_date_c,
        created_date
    from {{ source('salesforce_legalpad', 'time_entry_c') }}
    where is_deleted = false
    )

select *
from source
