-- stg_gong_data_cloud__calls.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        conversation_id,
        owner_id,
        workspace_id,
        conversation_key,

        -- String
        status,

        -- Dates
        effective_start_datetime::date as effective_start_date,

        -- Timestamps
        effective_start_datetime as effective_start_at,
        etl_modified_datetime as updated_at
    from {{ source('gong_data_cloud', 'calls') }}
    where is_deleted = false
)

select *
from final
