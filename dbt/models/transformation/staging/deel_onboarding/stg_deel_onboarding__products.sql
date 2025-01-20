-- stg_deel_onboarding__products.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_onboarding',
    unique_key = 'product_id',
    tags = ['hourly', 'onboarding']
  )
}}

with final as (
    select
        -- IDs
        id as product_id,
        go_to_faq_action_id,
        help_action_id,
        schedule_activation_action_id,

        -- Strings
        type as product_type,
        slug as product_slug,
        name as product_name,
        icon as product_icon,
        need_help_text as product_need_help_text,
        schedule_activation_call_title,
        schedule_activation_description,
        activation_call_scheduled_title,
        activation_call_scheduled_description,
        short_description,
        completion_feedback_title,
        completion_feedback_text,
        completion_review_title,
        completion_review_type,

        -- Numerics
        -- ORDER is a reserved keyword in Snowflake, so we need to use double quotes to escape it
        "ORDER" as order_num,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_onboarding', 'products') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
