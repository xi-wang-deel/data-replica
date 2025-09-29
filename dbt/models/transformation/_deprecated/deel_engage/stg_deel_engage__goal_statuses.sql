-- stg_deel_engage__goal_statuses

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- ids
        id as goal_status_id,
        company_id,
        position,

        -- strings
        label as goal_status_label,
        slug as goal_status_slug,

        -- timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- semi-structured data

    from {{ source('zavvy_public', 'goal_statuses') }}
    where
        _fivetran_deleted = false
)

select *
from final
