-- stg_deel_time_off__profiles.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as time_off_profile_id,
        hris_profile_id,
        client_profile_id,
        organization_id,
        uid,

        -- Strings
        country,
        worker_type,

        -- Numerics

        -- Dates
        end_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'profiles') }}
    where _fivetran_deleted = false
)

select *
from final
