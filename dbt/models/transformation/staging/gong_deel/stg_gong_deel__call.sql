-- stg_gong_deel__call.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        id as call_id,
        workspace_id,
        primary_user_id as user_id,
        client_unique_id as client_id,

        -- Numbers
        duration,

        -- Bolleans
        is_private,
        started::date as call_started_date,

        -- Timestamps
        scheduled,
        started,
        _fivetran_synced
    from {{ source('gongio', 'call') }}
    where _fivetran_deleted = false
)

select *
from final
