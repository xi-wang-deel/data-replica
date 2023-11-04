-- dim_gp_entities_historical.sql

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

count_entities as (
    select count(distinct payroll_legal_entity_id) as total_entities
    from gp_entity_settings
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

entities_w_active_payroll_event as (
    select
        payroll_legal_entity_id,
        count(distinct payroll_event_id) as open_payroll_events
    from {{ ref('fact_gp_payroll_cycles') }}
    where cycle_state in ('LOCKED', 'OPEN')
    group by 1
),

first_payroll_cycle_by_entity as (
    select
        payroll_legal_entity_id,
        min(first_cycle_generated_start_date) as first_payroll_cycle_generated_at
    from {{ ref('dim_gp_employments') }}
    group by 1
),

payment_method_update as (
    select
        legal_entity_id,
        min(case when payment_method = 'DEEL' then updated_at::date end) as switched_to_deel_payment_at
    from entities
    group by 1
),

organization_msa_upload_timestamp as ( -- note: msa is signed at organization / client level, not entity
    select
        organization_id,
        min(created_at) as gp_msa_uploaded_at
    from {{ ref('dim_public_files') }}
    where
        process_type = 'msa'
        and organization_id is not null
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
        entities.was_onboarded_with_existing_payroll_provider,
        entities.has_allowed_gp_employee_app_access,
        active_entities.payroll_legal_entity_id is not null as is_payroll_entity_active,
        active_payroll_event.payroll_legal_entity_id is not null as has_active_payroll_events,
        gp_entity_settings.deactivated_at is not null as is_deactivated_entity,
        coalesce(
            row_number() over (partition by entities.organization_id order by first_cycle.first_payroll_cycle_generated_at asc) = 1,
            false
        ) as is_first_onboarded_entity, -- first entity to onboard logic

        -- Numerics
        active_payroll_event.open_payroll_events,

        -- Timestamps
        payment_method_update.switched_to_deel_payment_at,
        gp_entity_settings.created_at as gp_enabled_at,
        first_cycle.first_payroll_cycle_generated_at,
        msa.gp_msa_uploaded_at,
        case
            when first_cycle.first_payroll_cycle_generated_at is not null
                then timestampdiff(hour, gp_entity_settings.created_at, first_cycle.first_payroll_cycle_generated_at)
            when first_cycle.first_payroll_cycle_generated_at is null
                then timestampdiff(hour, gp_entity_settings.created_at, current_timestamp())
        end as time_to_onboard_entity_hours_raw,
        round(case
            when time_to_onboard_entity_hours_raw >= 0
                then time_to_onboard_entity_hours_raw / 24
            else 0
        end, 2) as time_to_onboard_entity_days,
        iff(is_first_onboarded_entity = true, timestampdiff(hour, msa.gp_msa_uploaded_at, first_cycle.first_payroll_cycle_generated_at), null)
            as time_to_onboard_client_hours_raw,
        round(case
            when time_to_onboard_client_hours_raw >= 0
                then time_to_onboard_client_hours_raw / 24
            else 0
        end, 2) as time_to_onboard_client_days,
        entities.created_at,
        entities.updated_at,
        gp_entity_settings.deactivated_at,

        -- p90 calculation
        row_number() over (order by time_to_onboard_entity_days) as row_num,
        coalesce(row_num >= round(0.9 * entity_count.total_entities, 0), false) as is_p90

    from gp_entity_settings
        left join entities
            on gp_entity_settings.payroll_legal_entity_id = entities.legal_entity_id
        left join active_entities
            on gp_entity_settings.payroll_legal_entity_id = active_entities.payroll_legal_entity_id
        left join payment_method_update
            on gp_entity_settings.payroll_legal_entity_id = payment_method_update.legal_entity_id
        left join first_payroll_cycle_by_entity as first_cycle
            on gp_entity_settings.payroll_legal_entity_id = first_cycle.payroll_legal_entity_id
        left join entities_w_active_payroll_event as active_payroll_event
            on gp_entity_settings.payroll_legal_entity_id = active_payroll_event.payroll_legal_entity_id
        left join organization_msa_upload_timestamp as msa
            on entities.organization_id = msa.organization_id
        left join count_entities as entity_count
)

select * exclude row_num
from final
