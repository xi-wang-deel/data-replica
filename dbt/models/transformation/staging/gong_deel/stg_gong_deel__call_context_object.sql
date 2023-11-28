-- stg_gong_deel__call_context_object.sql

{{ config(
    materialized = 'view',
    schema = 'gong_deel',
    tags = ['bi_daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['call_id', 'object_id']) }} as unique_key,
        call_id,
        object_id,
        workspace_id,

        -- Strings
        object_type,

        -- Timestamps
        _fivetran_synced
    from {{ source('gongio', 'call_context_object') }}
    where _fivetran_deleted = false
)

select *
from final
