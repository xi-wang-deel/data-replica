-- stg_deel_onboarding__default_steps.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_onboarding',
    unique_key = 'entity_id',
    tags = ['hourly', 'onboarding']
  )
}}


with final as (
    select
        -- IDs
        id as default_step_id,
        default_checklist_id,
        action_id,
        view_action_id,

        -- Strings
        title,
        slug,
        icon,
        image,
        description,
        no_permission_alternative_description,

        -- Numerics
        -- ORDER is a reserved keyword in Snowflake, so we need to use double quotes to escape it
        "order" as order_num,

        -- Booleans
        is_dismissible,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_onboarding_stream', 'default_steps') }}
    where
        "_meta/op" != 'd'
        and
        deleted_at is null
)

select *
from final
