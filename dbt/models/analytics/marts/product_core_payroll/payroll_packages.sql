-- payroll_packages.sql

{{ config(
    materialized = 'table',
    unique_key = 'payroll_package_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core_payroll',
    tags = ['daily']
) }}

with packages as (
    select *
    from {{ ref('stg_deel_public__payroll_packages') }}
),

payroll_events as (
    select
        payroll_event_id,
        payroll_settings_id
    from {{ ref('stg_deel_employment__payroll_events') }}
),

gp_payroll_cycles as (
    select
        payroll_event_id,
        first_payroll_submitted_at,
        first_payroll_published_at,
        first_payroll_prm_uploaded_at,
        first_payroll_approved_at
    from {{ ref('fact_gp_payroll_cycles') }}
),

payroll_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
),

number_employees as (
    select
        packages.payroll_package_id,
        count(distinct epe.employment_id) as number_of_employees
    from packages
    left join {{ ref('stg_deel_employment__employment_payroll_events') }} epe
        on epe.payroll_event_id = packages.payroll_event_external_id
    {{ dbt_utils.group_by(n=1) }}
),

final as (
    select
        -- IDs
        packages.payroll_package_id,
        payroll_settings.payroll_settings_id,
        packages.legal_entity_id,
        packages.payroll_event_external_id,
        packages.icp_id,
        packages.uploader_id,

        -- Strings
        payroll_settings.experience_type,
        payroll_settings.cycle_type,
        packages.country,
        packages.package_type,
        packages.payroll_event_external_type,
        packages.upload_status,
        packages.payroll_event_external_reference,

        -- Numerics
        coalesce(packages.number_of_employees, number_employees.number_of_employees) as number_of_employees,
        packages.number_of_payslips,

        -- Booleans
        payroll_settings.has_embedded_payroll_enabled,
        payroll_settings.is_payroll_entity_setting_active,
        payroll_settings.is_soft_gp_enabled,
        packages.is_correction,

        -- Dates
        packages.work_cycle_start_date,
        packages.work_cycle_end_date,

        -- Timestamps
        packages.created_at,
        packages.uploaded_at,
        packages.updated_at,
        packages.published_at,
        packages.deleted_at,
        gp_payroll_cycles.first_payroll_submitted_at as first_gp_payroll_submitted_at,
        gp_payroll_cycles.first_payroll_published_at as first_gp_payroll_published_at,
        gp_payroll_cycles.first_payroll_prm_uploaded_at as first_gp_payroll_prm_uploaded_at,
        gp_payroll_cycles.first_payroll_approved_at as first_gp_payroll_approved_at

    from packages
    left join payroll_events
        on payroll_events.payroll_event_id = packages.payroll_event_external_id
    left join payroll_settings
        on payroll_settings.payroll_settings_id = payroll_events.payroll_settings_id
    left join number_employees
        on number_employees.payroll_package_id = packages.payroll_package_id
    left join gp_payroll_cycles
        on gp_payroll_cycles.payroll_event_id = packages.payroll_event_external_id
)

select *
from final
