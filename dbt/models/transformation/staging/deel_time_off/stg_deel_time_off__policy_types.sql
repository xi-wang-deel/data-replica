-- stg_deel_time_off__policy_types.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as policy_type_id,
        uid,

        -- Strings
        name,
        description,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'policy_types') }}
    where _fivetran_deleted = FALSE
)

select *
from final
