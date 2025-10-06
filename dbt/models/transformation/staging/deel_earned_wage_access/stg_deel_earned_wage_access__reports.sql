-- stg_deel_earned_wage_access__reports.sql

{{ config(
    materialized = 'view',
    schema = 'deel_earned_wage_access',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        id as ewa_reports_id,
        -- Strings
        type,
        s3_url,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        delivered_at::timestamp_tz as delivered_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at
        -- Semi-structured data
    from {{ source('deel_earned_wage_access_stream', 'reports') }}
    where "_meta/op" != 'd'
)

select *
from final
