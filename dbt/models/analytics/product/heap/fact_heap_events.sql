{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with users as (
    select *
    from {{ ref('users') }}
),

events as (
    select *
    from {{ ref('events') }}
),

final as (
    select
        -- IDs
        e.heap_event_id,
        e.parameter_organization_id,
        e.parameter_contract_id,
        e.parameter_contract_oid,
        e.global_parameter_profile_id,
        u.heap_user_id,

        -- Strings
        e.parameter_event_area,
        e.parameter_event_category,
        e.parameter_event_product,
        e.parameter_event_action,
        e.parameter_work_email,
        e.parameter_proposed_offer,
        e.parameter_selected_coverage,
        e.parameter_type_of_worker,
        e.parameter_contract_type,
        e.global_parameter_account,

        -- Numerics
        u.parameter_ab_coverage_picker,

        -- Booleans
        e.global_parameter_deel_internal,


        -- Dates

        -- Timestamps
        e.event_timestamp

        -- Semi-structured data

    from events as e

    left join users as u
        on e.heap_user_id = u.heap_user_id
)

select *
from final
