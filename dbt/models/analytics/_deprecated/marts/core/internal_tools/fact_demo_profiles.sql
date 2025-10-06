-- fact_demo_profiles

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "core",
    tags = ["daily", "demo"],
    enabled = false
) }}

with final as (
    select
        demo_profile_id,
        user_id,
        created_at,
        is_employee,
        profile_type,
        name,
        data,
        data:demoStatus::varchar as demo_status,
        data:completeClientChecklist::varchar as has_client_checklist
    from
        {{ ref("stg_deel_demo__profile") }}
    where data is not null
)

select * from final
