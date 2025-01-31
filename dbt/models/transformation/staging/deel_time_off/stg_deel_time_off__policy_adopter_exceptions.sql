-- stg_deel_time_off__policy_adopter_exceptions.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as policy_adopter_exception_id,
        uid,
        policy_id,
        adopter_id,

        -- Strings
        adopter_type,

        -- Booleans
        _fivetran_deleted,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'policy_adopter_exceptions') }}
    where _fivetran_deleted = false
)

select *
from final
