-- stg_deel_onboarding__checklists.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_onboarding',
    unique_key = 'checklist_id',
    tags = ['hourly', 'onboarding']
  )
}}

with final as (
    select
        -- IDs
        id as checklist_id,
        active_product_id,
        entity_id,
        default_checklist_id,

        -- Strings

        -- Numerics
        -- ORDER is a reserved keyword in Snowflake, so we need to use double quotes to escape it
        "ORDER" as order_num,

        -- Booleans
        is_migrated,
        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        completed_at,
        dismiss_date,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_onboarding', 'checklists') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
