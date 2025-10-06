-- stg_deel_engage__ai_generation_request_generations

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'ai_generation_request_generation_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as ai_generation_request_generation_id,
        ai_generation_request_id,
        generation_id,

        -- Strings
        {{ convert_pascal_to_snake_case('generation_type') }} as generation_type,

        -- Timestamps
        ai_generation_finished_at,
        ai_generation_failed_at,
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'ai_generation_request_generations') }}
    where
        _fivetran_deleted = false
)

select *
from final
