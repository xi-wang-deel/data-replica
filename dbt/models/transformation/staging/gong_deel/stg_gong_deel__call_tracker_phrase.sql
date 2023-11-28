-- stg_gong_deel__call_tracker_phrase.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['call_tracker_id', 'call_id', 'phrase']) }} as unique_key,
        call_tracker_id,
        call_id,

        -- Strings
        phrase,

        -- Numbers
        count as count_phrase,

        -- Timestamps
        _fivetran_synced
    from {{ source('gongio', 'call_tracker_phrase') }}
    where _fivetran_deleted = false
)

select *
from final
