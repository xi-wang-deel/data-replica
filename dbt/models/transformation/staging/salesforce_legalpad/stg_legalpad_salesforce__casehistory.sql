--stg_legalpad_salesforce__casehistory.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        ID as case_history_record_id,
        case_id as sf_case_id,
        created_by_id,

        -- Strings
        field,
        data_type,
        old_value,
        new_value,

        -- Dates
        created_date,
        _fivetran_synced
    from {{ source('salesforce_legalpad', 'case_history') }}
    where
        is_deleted = FALSE
    )
select
    *
from
    source