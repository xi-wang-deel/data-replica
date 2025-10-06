-- stg_deel_engage__competency

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'competency_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as competency_id,
        company_id,

        -- Strings
        title as competency_title,
        slug_as_translation_key,

        -- Numerics
        created_by_company_user_id,
        updated_by_company_user_id,

        -- Booleans
        is_zavvy_verified as is_deel_engage_verified,

        -- Timestamps
        created_at,
        updated_at,
        archived_at,
        last_activity_at,
        _fivetran_synced

    from {{ source('zavvy_public', 'competencies') }}
    where
        _fivetran_deleted = false
)

select * from final
