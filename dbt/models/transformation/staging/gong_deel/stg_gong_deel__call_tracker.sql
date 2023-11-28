-- stg_gong_deel__call_tracker.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['id', 'call_id', 'name']) }} as unique_key,
        id as call_tracker_id,
        call_id,
        workspace_id,

        -- Strings
        name as call_tracker_name,
        type as call_tracker_type,

        -- Numbers
        count as count_call_tracker,

        -- Timestamps
        _fivetran_synced
    from {{ source('gongio', 'call_tracker') }}
    where _fivetran_deleted = false
)

select *
from final
