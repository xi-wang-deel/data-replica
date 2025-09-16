-- stg_gong_data_cloud__users.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        user_id,
        manager_id,

        -- Strings
        first_name,
        last_name,
        title as job_title,
        email_address,

        -- Booleans
        active as is_active,

        -- Timestamps
        etl_modified_datetime as updated_at
    from {{ source('gong_data_cloud', 'users') }}
    where
        valid_to_datetime is null
        and is_deleted = false
)

select *
from final
