-- stg_deel_time_off__policy_worker_types.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as policy_worker_type_id,
        policy_id,

        -- Strings
        worker_type,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'policy_worker_types') }}
    where _fivetran_deleted = FALSE
)

select *
from final
