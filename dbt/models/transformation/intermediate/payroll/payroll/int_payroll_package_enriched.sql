-- int_payroll_package_enriched.sql

{{ config(
    materialized = 'table',
    unique_key = 'payroll_package_id',
    schema = 'payroll',
    tags = ['hourly']
) }}

with packages as (
    select *
    from {{ ref('stg_deel_public__payroll_packages') }}
),

number_employees as (
    select
        packages.payroll_package_id,
        count(distinct epe.employment_id) as number_of_employees
    from packages
        left join {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
            on packages.payroll_event_external_id = epe.payroll_event_id
    group by packages.payroll_package_id
),

gp_gl_report as (
    select
        payroll_package_external_id,
        payroll_legal_entity_id,
        gp_gl_template_id
    from {{ ref('stg_deel_employment__global_ledger_reports') }}
),

vendor_mapping as (
    select
        p.payroll_package_id,
        vm.vendor,
        p.uploader_id in (-54322, -100) as has_payroll_vendor_integration,
        vm.vendor_entity_created_at
    from packages as p
        inner join {{ ref('int_vendor_entities_history') }} as vm
            on
                p.legal_entity_id = vm.legal_entity_id
                and p.work_cycle_start_date between vm.vendor_entity_created_at::date and vm.lead_vendor_integrated_at::date
    where p.package_type in ('GPPayslips', 'payslips')
    qualify row_number() over (partition by p.payroll_package_id order by vm.vendor_entity_created_at desc) = 1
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
        packages.customer_deliverable_id,
        packages.auto_publish_settings_id,
        gp_gl_report.gp_gl_template_id,

        -- Strings
        packages.payroll_event_external_version,
        packages.description,
        packages.country,
        packages.package_type,
        packages.file,
        packages.ai_extraction_summary,
        packages.publish_comment,
        packages.correction_reason,
        packages.upload_status,
        packages.discrepancy_reason,
        vm.vendor,

        -- Numerics
        coalesce(packages.number_of_employees, number_employees.number_of_employees) as number_of_employees,
        packages.number_of_payslips,

        -- Booleans
        packages.is_correction,
        packages.synced_payslips_with_sftp,
        coalesce(vm.has_payroll_vendor_integration, false) as has_payroll_vendor_integration,

        -- Dates
        packages.work_cycle_start_date,
        packages.work_cycle_end_date,

        -- Timestamps
        packages.published_at,
        packages.uploaded_at,
        packages.created_at,
        packages.updated_at,
        packages.deleted_at,
        vm.vendor_entity_created_at

        -- Semi-structured data
    from packages
        left join gp_gl_report
            on packages.payroll_package_id = gp_gl_report.payroll_package_external_id
        left join number_employees
            on packages.payroll_package_id = number_employees.payroll_package_id
        left join vendor_mapping as vm
            on packages.payroll_package_id = vm.payroll_package_id
)

select *
from final
