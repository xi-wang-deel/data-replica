-- stg_deel_engage__ai_generation_requests

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'ai_generation_request_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as ai_generation_request_id,
        requested_by_company_user_id,

        -- Strings
        type as generation_request_type,

        -- JSON/Variant Data
        params,

        -- Timestamps
        ai_generation_enqueued_at,
        ai_generation_started_at,
        ai_generation_failed_at,
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'ai_generation_requests') }}
    where
        _fivetran_deleted = false
)

select *
from final
