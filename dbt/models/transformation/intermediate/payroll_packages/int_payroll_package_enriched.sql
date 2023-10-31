-- int_payroll_package_enriched.sql

{{ config(
    materialized = 'table',
    unique_key = 'payroll_package_id',
    schema = 'core_payroll',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with packages as (
    select *
    from {{ ref('stg_deel_public__payroll_packages') }}
),

number_employees as (
    select
        packages.payroll_package_id,
        count(distinct employment_payroll_event.employment_id) as number_of_employees
    from packages
        left join {{ ref('stg_deel_employment__employment_payroll_events') }} as employment_payroll_event
            on employment_payroll_event.payroll_event_id = packages.payroll_event_external_id
    {{ dbt_utils.group_by(n=1) }}
),

gp_gl_report as (
    select
        payroll_package_external_id,
        payroll_legal_entity_id,
        global_general_ledger_report_template_id
    from {{ ref('stg_deel_employment__global_ledger_reports') }}
),

final as (
    select
        -- IDs
        packages.payroll_package_id,
        case
            when gp_gl_report.payroll_package_external_id is not null then coalesce(packages.legal_entity_id, gp_gl_report.payroll_legal_entity_id)
            else packages.legal_entity_id
        end as legal_entity_id,
        packages.uploader_id,
        packages.rejecter_id,
        packages.payroll_event_id,
        packages.payroll_event_external_id,
        packages.payroll_event_external_reference,
        packages.payroll_event_external_type,
        packages.icp_id,
        gp_gl_report.global_general_ledger_report_template_id,

        -- Strings
        packages.description,
        packages.country,
        packages.package_type,
        packages.file,
        packages.ai_extraction_summary,
        packages.publish_comment,
        packages.correction_reason,
        packages.upload_status,
        packages.discrepancy_reason,

        -- Numerics
        coalesce(packages.number_of_employees, number_employees.number_of_employees) as number_of_employees,
        packages.number_of_payslips,

        -- Booleans
        packages.is_correction,
        packages.synced_payslips_with_sftp,

        -- Dates
        packages.work_cycle_start_date,
        packages.work_cycle_end_date,

        -- Timestamps
        packages.published_at,
        packages.uploaded_at,
        packages.created_at,
        packages.updated_at,
        packages.deleted_at

        -- Semi-structured data
    from packages
        left join gp_gl_report
            on packages.payroll_package_id = gp_gl_report.payroll_package_external_id
        left join number_employees
            on packages.payroll_package_id = number_employees.payroll_package_id
)

select *
from final
