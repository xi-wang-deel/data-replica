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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at
        -- Semi-structured data
    from {{ source('deel_earned_wage_access_stream', 'withdrawal_reports') }}
    where "_meta/op" != 'd'
)

select *
from final
