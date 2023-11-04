-- stg_gong_deel__users.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        id as user_id,
        manager_id,

        -- Strings
        first_name,
        last_name,
        title,
        email_address,

        -- Booleans
        active as is_active,

        -- Timestamps
        created as created_at,
        _fivetran_synced
    from {{ source('gongio', 'users') }}
    where _fivetran_deleted = false
)

select *
from final
