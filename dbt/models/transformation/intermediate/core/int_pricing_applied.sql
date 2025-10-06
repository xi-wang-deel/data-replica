--int_pricing_applied.sql
{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly']
  )
}}

with pricing_configurations as (
    select * from {{ ref('stg_deel_public__pricing') }}
),

pricing_applied_log as (
    select * from {{ ref('stg_deel_public__pricing_applied') }}
),

-- Joining configurations and log together
final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['config.pricing_id', 'log.pricing_applied_id']) }} as unique_key,
        config.pricing_id,
        config.creator_id,
        config.fallback_pricing_id,
        log.pricing_applied_id,
        log.legal_entity_id,
        log.organization_id,
        log.team_id,
        log.agreement_id,

        -- Strings
        config.description,
        config.fee_type,
        config.type,
        config.product_type,
        config.pricing_plan_name,

        -- Numerics
        config.pricing_plan_fee,
        config.salary_fee,
        config.expires_after,
        config.trial_expires_after,
        config.warranty_amount,
        config.minimum_seats,

        -- Booleans
        config.is_standard,
        log.pricing_applied_id is not null as was_applied,
        -- Dates

        -- Timestamps
        log.created_at as applied_at,
        log.updated_at as applied_updated_at,
        log.pricing_expired_at,
        log.pricing_expires_at,
        log.trial_expires_at,
        config.created_at as config_created_at,
        config.updated_at as config_updated_at

        -- Semi structured data
    from pricing_configurations as config
        left join pricing_applied_log as log
            on config.pricing_id = log.pricing_id
)

select * from final
