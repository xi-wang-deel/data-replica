-- dim_payroll_entities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'payroll_settings_id',
    tags = ['hourly']
) }}

with entity_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where
        experience_type in ('GP', 'EOR', 'PEO')
        and is_payroll_entity_setting_active
),

entities as (
    select *
    from {{ ref('dim_legal_entity') }}
),

payment_method_update as (
    select
        legal_entity_id,
        min(case when payment_method = 'DEEL' then updated_at::date end) as switched_to_deel_payment_date
    from entities
    group by 1
),

active_entities as (
    select distinct payroll_legal_entity_id
    from {{ ref('fact_payroll_entities_activity') }}
    where
        experience_type in ('GP', 'EOR', 'PEO')
        --just incase there is a delay in refresh at midnight
        and date = current_date - 1
),

final as (
    select
        -- IDs
        entity_settings.payroll_settings_id,
        entity_settings.payroll_legal_entity_id,
        entity_settings.icp_id,
        entities.organization_id,

        -- Strings
        entity_settings.cycle_type,
        entities.legal_entity_name,
        entities.country_code,
        entities.payment_method,

        -- Booleans
        entity_settings.is_payroll_entity_setting_active,
        active_entities.payroll_legal_entity_id is not null as is_payroll_entity_active,
        entities.is_gp_expenses_enabled,

        -- Dates
        payment_method_update.switched_to_deel_payment_date,

        -- Timestamps
        entities.created_at,
        entities.updated_at

    from entity_settings
        left join entities
            on entity_settings.payroll_legal_entity_id = entities.legal_entity_id
        left join active_entities
            on entity_settings.payroll_legal_entity_id = active_entities.payroll_legal_entity_id
        left join payment_method_update
            on entity_settings.payroll_legal_entity_id = payment_method_update.legal_entity_id
)

select *
from final
