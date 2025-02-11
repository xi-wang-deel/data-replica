-- dim_payroll_settings

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'payroll_settings_id',
    tags = ['hourly']
) }}

with

-- Adding sources
stg_payroll_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
),

dim_legal_entities as (
    select *
    from {{ ref('dim_legal_entity') }}
),

stg_payroll_settings_enriched as (
    select
        ps.*,
        le.organization_id,
        le.legal_entity_name,
        le.country_code
    from stg_payroll_settings as ps
    inner join dim_legal_entities as le
        on ps.payroll_legal_entity_id = le.legal_entity_id
),

-- Flagging entities with two or more active payroll settings. To be moved for a entity level model
entities_multiple_settings as (
    select
        payroll_legal_entity_id,
        count_if(is_payroll_entity_setting_active) as count_entity_active_settings
    from stg_payroll_settings
    group by payroll_legal_entity_id
),

-- Counting the live entities at the time of deactivation at the organization level
live_entities_count as (
    select 
        t1.organization_id,
        t1.payroll_settings_id,
        count(t2.payroll_legal_entity_id) AS live_entities_at_deactivation
    from stg_payroll_settings_enriched t1
    left join stg_payroll_settings_enriched t2
        on t1.organization_id = t2.organization_id
        and (t2.deactivated_at is null or t2.deactivated_at > t1.deactivated_at)
    where t1.deactivated_at is not null
    group by 1, 2
),

final as (
    select
        -- IDs
        ps.payroll_settings_id,
        ps.icp_id,
        ps.payroll_legal_entity_id,
        ps.organization_id,
        ps.deactivated_by_user_id,

        -- Strings
        ps.payroll_settings_name,
        ps.experience_type,
        ps.cycle_type,
        ps.legal_entity_name,
        ps.country_code,
        ps.deactivation_reason,
        ps.deactivation_subreason,
        ps.deactivation_reason_additional_details,

        -- Booleans
        ps.has_embedded_payroll_enabled,
        ps.is_payroll_entity_setting_active,
        ps.is_soft_gp_enabled,
        ems.count_entity_active_settings > 1 as has_entity_multiple_active_settings,

        -- Dates

        -- Numeric
        live_entities_count.live_entities_at_deactivation,

        -- Timestamps
        ps.created_at,
        ps.updated_at,
        ps.deactivated_at

    from stg_payroll_settings_enriched as ps
        left join entities_multiple_settings as ems
            on ps.payroll_legal_entity_id = ems.payroll_legal_entity_id
        left join live_entities_count
            on live_entities_count.payroll_settings_id = ps.payroll_settings_id
)

select *
from final
