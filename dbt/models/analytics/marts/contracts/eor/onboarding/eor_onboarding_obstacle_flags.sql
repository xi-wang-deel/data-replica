-- eor_onboarding_obstacle_flags.sql

{{
  config(
    materialized = 'table',
    unique_key = 'eor_contract_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly']
  )
}}

with final as (

    select

        -- Primary key
        eor_contract_id,

        -- IDs
        onboarding_flow_id,

        -- Numerics
        onboarding_duration_days,
        qes_count,
        onboarding_duration_percentile_group,

        -- Booleans
        is_ea_wet_ink_signature_required,
        has_redline,
        has_qes,
        is_hourly,
        has_mobility_visa,
        has_ea_client_review,
        has_amendment_pre_ea,
        has_no_obstacles,

        -- Timestamps
        first_redline_requested_at

    from {{ ref('int_eor_onboarding_obstacle_flags') }}

)

select *
from final
