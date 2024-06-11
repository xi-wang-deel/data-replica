--stg_deel_peo__peo_user_events.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_user_event_id,
        public_id,
        deel_contract_id,
        deel_profile_id,
        resource_id,

        -- Strings
        description,
        event_type,
        user_type,

        -- Numerics

        -- Booleans

        -- Dates
        event_date,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_peo', 'peo_user_events') }}
    where _fivetran_deleted = false
)

select *
from final
