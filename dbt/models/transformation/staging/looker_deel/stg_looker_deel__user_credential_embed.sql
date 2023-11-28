-- stg_looker_deel__user_credential_embed.sql

{{
  config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as user_credential_embed_id,
        external_user_id,
        user_id,

        -- Booleans
        true as is_embedded_user,

        -- Timestamps
        created_at,
        _fivetran_synced

    from {{ source('looker', 'user_credential_embed') }}
    where _fivetran_deleted = false
)

select *
from final
