--stg_deel_peo__peo_benefit_windows.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_benefit_window_id,
        peo_client_id,

        -- Strings
        case
            when current_date > end_date then 'EXPIRED'
            when current_date > start_date then 'ACTIVE'
            when current_date <= start_date then 'NOT STARTED'
        end as status,

        -- Numerics

        -- Booleans

        -- Dates
        start_date,
        end_date,
        onboarding_deadline,

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_peo', 'peo_benefit_windows') }}
    where _fivetran_deleted = false
)

select *
from final
