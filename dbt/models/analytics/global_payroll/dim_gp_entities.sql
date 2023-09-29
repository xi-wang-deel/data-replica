-- dim_gp_entities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with gp_entity_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where experience_type = 'GP'
),

entities as (
    select *
    from {{ ref('dim_legal_entity') }}
),

active_entities as (
    select distinct payroll_legal_entity_id
    from {{ ref('dim_gp_employments') }}
    where actual_contract_status = 'in_progress'
),

payment_method_update as (
    select
        legal_entity_id,
        min(case when payment_method = 'DEEL' then updated_at::date end) as switched_to_deel_payment_at
    from entities
    group by 1
),

final as (
    select
        -- IDs
        gp_entity_settings.payroll_legal_entity_id,
        gp_entity_settings.icp_id,
        entities.organization_id,

        -- Strings
        gp_entity_settings.cycle_type,
        entities.legal_entity_name,
        entities.country_code,
        entities.payment_method,

        -- Booleans
        gp_entity_settings.is_payroll_entity_setting_active,
        gp_entity_settings.has_embedded_payroll_enabled,
        gp_entity_settings.is_soft_gp_enabled,
        active_entities.payroll_legal_entity_id is not null as is_payroll_entity_active,

        -- Dates
        payment_method_update.switched_to_deel_payment_at,
        entities.created_at,
        entities.updated_at

    from gp_entity_settings
        left join entities
            on gp_entity_settings.payroll_legal_entity_id = entities.legal_entity_id
        left join active_entities
            on gp_entity_settings.payroll_legal_entity_id = active_entities.payroll_legal_entity_id
        left join payment_method_update
            on gp_entity_settings.payroll_legal_entity_id = payment_method_update.legal_entity_id
)

select *
from final
