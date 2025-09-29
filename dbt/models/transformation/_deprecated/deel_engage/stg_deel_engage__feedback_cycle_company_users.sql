-- stg_zavvy__feedback_cycle_company_users.sql

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'feedback_cycle_company_user_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}



with final as (
    select
        -- IDs
        id as feedback_cycle_company_user_id,
        feedback_cycle_id,
        company_user_id,
        duplicated_from_id,
        created_by_feedback_cycle_participation_automation_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('zavvy_public', 'feedback_cycle_company_users') }}
    where
        _fivetran_deleted = false
)

select *
from final
