-- payroll_packages.sql

{{ config(
    materialized = 'table',
    unique_key = 'payroll_package_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with packages as (
    select *
    from {{ ref('int_payroll_package_enriched') }}
),

payroll_events as (
    select
        payroll_event_id,
        payroll_settings_id
    from {{ ref('stg_deel_employment__payroll_events') }}
),

payroll_cycles as (
    select
        payroll_event_id,
        first_payroll_submitted_at,
        first_payroll_published_at,
        first_payroll_prm_uploaded_at,
        first_payroll_approved_at
    from {{ ref('fact_payroll_cycles') }}
),

payroll_settings as (
    select *
    from {{ ref('stg_deel_employment__payroll_settings') }}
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
        packages.gp_gl_template_id,
        packages.customer_deliverable_id,

        -- Strings
        payroll_settings.experience_type,
        payroll_settings.cycle_type,
        packages.country,
        packages.package_type,
        packages.payroll_event_external_type,
        packages.upload_status,
        packages.payroll_event_external_reference,
        packages.description,

        -- Numerics
        packages.number_of_employees,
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
        payroll_cycles.first_payroll_submitted_at,
        payroll_cycles.first_payroll_published_at,
        payroll_cycles.first_payroll_prm_uploaded_at,
        payroll_cycles.first_payroll_approved_at

    from packages
        left join payroll_events
            on packages.payroll_event_external_id = payroll_events.payroll_event_id
        left join payroll_settings
            on payroll_events.payroll_settings_id = payroll_settings.payroll_settings_id
        left join payroll_cycles
            on packages.payroll_event_external_id = payroll_cycles.payroll_event_id
)

select *
from final
