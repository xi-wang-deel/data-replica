-- equipment_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        hofy_equipment_id,
        hofy_equipment_contract_id,
        hofy_organization_id,
        provided_equipment_id,
        provided_equipment_contract_id,
        provided_equipment_organization_id,
        any_equipment_id,
        any_equipment_contract_id,
        any_equipment_organization_id,

        -- Strings
        hofy_equipment_contract_type,
        provided_equipment_contract_type,
        provided_equipment_type,
        any_equipment_contract_type,

        -- Numerics

        -- Booleans
        is_month_last_day_or_now

        -- Dates
            as date,

        -- Timestamps
        delivered_at,
        collection_requested_at,
        hofy_equipment_created_at,
        monthly_invoicing_start_date,
        provided_equipment_ended_at,
        provided_equipment_created_at,
        activated_at,
        deactivated_at

        -- Semi-structured data

    from {{ ref('int_equipment_activity') }}
)

select *
from final
