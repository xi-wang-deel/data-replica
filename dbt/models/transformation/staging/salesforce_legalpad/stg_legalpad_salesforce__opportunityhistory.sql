--stg_legalpad_salesforce__opportunityhistory.sql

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
        ID as opportunity_history_id,
        opportunity_id,
        created_by_id,

        -- Strings
        stage_name,
        forecast_category,

        -- Numerics
        amount,
        prev_amount,
        expected_revenue,
        probability,

        -- Dates
        close_date,
        prev_close_date,
        created_date,
        system_modstamp
    from {{ source('salesforce_legalpad', 'opportunity_history') }}
    where is_deleted = false
    )
select
    *
from
    source