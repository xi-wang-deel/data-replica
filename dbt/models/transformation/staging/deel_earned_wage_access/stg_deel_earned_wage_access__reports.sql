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
        delivered_at,
        created_at,
        updated_at,
        deleted_at
        -- Semi-structured data
    from {{ source('deel_earned_wage_access', 'reports') }}
    where _fivetran_deleted = false
)

select *
from final
