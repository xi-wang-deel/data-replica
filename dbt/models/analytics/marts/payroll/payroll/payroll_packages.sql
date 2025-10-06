-- payroll_packages.sql

{{ config(
    materialized = 'table',
    unique_key = 'payroll_package_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with prms as (
    /* getting the PRMs email to identify packages uploaded by PRMs */
    select distinct
        assigned_user_id,
        assigned_email
    from {{ ref('dim_country_assignments') }}
    where assigned_role in ('PYG PRM', 'PRM PEO', 'PRM Backup', 'PRM')
),

uploader_job_title as (
    select
        work_email,
        job_title
    from {{ ref('dim_deelers_categorization') }}
),

final as (
    select
        -- IDs
        packages.payroll_package_id,
        payroll_events.payroll_settings_id,
        packages.legal_entity_id,
        packages.payroll_event_external_id,
        packages.icp_id,
        packages.uploader_id,
        packages.gp_gl_template_id,
        packages.customer_deliverable_id,
        packages.auto_publish_settings_id,

        -- Strings
        payroll_events.experience_type,
        payroll_events.cycle_type,
        packages.country,
        packages.package_type,
        packages.payroll_event_external_type,
        packages.payroll_event_external_version,
        packages.upload_status,
        packages.payroll_event_external_reference,
        packages.description,
        packages.vendor,
        uploader.email as uploader_email,
        ujt.job_title as uploader_job_title,

        -- Numerics
        packages.number_of_employees,
        packages.number_of_payslips,

        -- Booleans
        payroll_events.has_embedded_payroll_enabled,
        payroll_events.is_payroll_entity_setting_active,
        payroll_events.is_soft_gp_enabled,
        packages.is_correction,
        packages.has_payroll_vendor_integration,
        (prms.assigned_email is not null or uploader_email like '%+prm%') as is_uploader_prm,

        -- Dates
        packages.work_cycle_start_date,
        packages.work_cycle_end_date,

        -- Timestamps
        packages.created_at,
        packages.uploaded_at,
        packages.updated_at,
        packages.published_at,
        packages.deleted_at,
        packages.vendor_entity_created_at,
        cycle_steps.first_payroll_submitted_at,
        cycle_steps.first_payroll_published_at,
        cycle_steps.first_payroll_prm_uploaded_at,
        cycle_steps.first_payroll_approved_at

    from {{ ref('int_payroll_package_enriched') }} as packages
        left join {{ ref('int_payroll_events') }} as payroll_events
            on packages.payroll_event_external_id = payroll_events.payroll_event_id
        left join {{ ref('int_payroll_calendar_steps_mapped') }} as cycle_steps
            on packages.payroll_event_external_id = cycle_steps.payroll_event_id
        left join {{ ref('dim_user') }} as uploader
            on packages.uploader_id = uploader.user_id
        left join prms
            on packages.uploader_id = prms.assigned_user_id
        left join uploader_job_title as ujt
            on uploader.email = ujt.work_email
)

select *
from final
