-- eor_amendment_flow_items.sql

{{ config(
    materialized = "table",
    unique_key = 'amendment_flow_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor']
) }}

with final as (

    select
        -- Primary Key
        unique_key,

        -- IDs
        amendment_item_id,
        amendment_flow_id,
        custom_amendment_item_id,
        custom_amendment_legal_ticket_id,
        amendment_settings_id,

        -- Strings
        item,
        context,
        amendment_type,
        previous_value,
        new_value,
        custom_amendment_status,
        custom_amendment_rejection_reason,
        custom_amendment_description,
        setting_type,
        setting_country,

        -- Booleans
        is_admin_update,
        is_countersign_enabled,
        is_probation_removal_allowed,
        is_backdating_allowed

    from {{ ref('int_eor_amendment_flow_items') }}

)

select *
from final
