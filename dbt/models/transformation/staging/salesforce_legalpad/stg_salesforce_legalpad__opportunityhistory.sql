--stg_salesforce_legalpad__opportunityhistory.sql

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
            id as opportunity_history_id,
            opportunity_id,
            created_by_id,

            -- strings
            stage_name,
            forecast_category,

            -- numerics
            amount,
            prev_amount,
            expected_revenue,
            probability,

            -- dates
            close_date,
            prev_close_date,
            created_date,
            system_modstamp
    from {{ source('salesforce_legalpad', 'opportunity_history') }}
    where is_deleted = false
    )

select *
from source
