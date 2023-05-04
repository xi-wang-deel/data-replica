-- stg_deel_time_off__policy_adopters.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id,
        policy_id,
        uid,

        -- Strings
        adopter_id,
        adopter_type,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'policy_adopters') }}
    where _fivetran_deleted = FALSE
)

select *
from final
