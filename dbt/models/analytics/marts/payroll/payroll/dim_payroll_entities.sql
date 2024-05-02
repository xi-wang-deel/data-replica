-- dim_payroll_entities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'payroll_legal_entity_id',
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

g2n_variance_rollout as (
    select
        pe.payroll_legal_entity_id,
        min(g2nv.created_at) as first_g2n_variance_created_at
    from {{ ref('stg_deel_public__g2n_report_items_variances') }} as g2nv
        inner join {{ ref('int_payroll_events') }} as pe
            on g2nv.payroll_event_id = pe.payroll_event_id
    group by pe.payroll_legal_entity_id
),

final as (
    select
        -- IDs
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
        g.first_g2n_variance_created_at,
        entities.created_at,
        entities.updated_at

    from entity_settings
        left join entities
            on entity_settings.payroll_legal_entity_id = entities.legal_entity_id
        left join active_entities
            on entity_settings.payroll_legal_entity_id = active_entities.payroll_legal_entity_id
        left join payment_method_update
            on entity_settings.payroll_legal_entity_id = payment_method_update.legal_entity_id
        left join g2n_variance_rollout as g
            on entity_settings.payroll_legal_entity_id = g.payroll_legal_entity_id
)

select *
from final
