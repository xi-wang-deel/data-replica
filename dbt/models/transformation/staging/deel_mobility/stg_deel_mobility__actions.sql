--stg_deel_mobility__actions.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}

with final as (
    select
        --ids
        id as action_id,
        process_id,

        --strings
        user_type,
        action_type,

        --boolean
        is_optional,

        --timestamps
        created_at,
        updated_at,
        due_date,
        _fivetran_synced,

        --semi-structured
        meta_data

    from {{ source('deel_mobility', 'actions') }}
    where _fivetran_deleted = false
)

select *
from final
