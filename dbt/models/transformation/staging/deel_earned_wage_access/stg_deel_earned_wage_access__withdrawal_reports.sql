-- stg_deel_earned_wage_access__withdrawal_reports.sql

{{ config(
    materialized = 'view',
    schema = 'deel_earned_wage_access',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id as ewa_withdrawal_reports_id,
        withdrawal_id,
        report_id,
        -- Strings
        type,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at
        -- Semi-structured data
    from {{ source('deel_earned_wage_access', 'withdrawal_reports') }}
    where _fivetran_deleted = false
)

select *
from final
