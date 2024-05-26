-- fact_pricing_applied.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_pricing',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        unique_key,
        pricing_id,
        creator_id,
        fallback_pricing_id,
        pricing_applied_id,
        legal_entity_id,
        organization_id,
        team_id,
        agreement_id,

        -- Strings
        description,
        fee_type,
        type,
        product_type,
        pricing_plan_name,

        -- Numerics
        pricing_plan_fee,
        salary_fee,
        expires_after,
        trial_expires_after,
        warranty_amount,

        -- Booleans
        is_standard,
        was_applied,
        -- Dates

        -- Timestamps
        applied_at,
        applied_updated_at,
        pricing_expired_at,
        pricing_expires_at,
        trial_expires_at,
        config_created_at,
        config_updated_at
    from {{ ref('int_pricing_applied') }}
)

select * from final
