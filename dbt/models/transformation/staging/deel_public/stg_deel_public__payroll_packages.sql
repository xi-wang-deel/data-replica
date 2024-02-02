-- stg_deel_public__payroll_packages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_package_id,
        legal_entity_id,
        uploader_id,
        rejecter_id,
        payroll_event_id,
        payroll_event_external_id,
        payroll_event_external_reference,
        payroll_event_external_type,
        icp_id,

        -- Strings
        description,
        country,
        package_type,
        file,
        ai_extraction_summary,
        publish_comment,
        correction_reason,
        upload_status,
        discrepancy_reason,

        -- Numerics
        number_of_employees,
        number_of_payslips,

        -- Booleans
        is_correction,
        synced_payslips_with_sftp,

        -- Dates
        work_cycle_start as work_cycle_start_date,
        work_cycle_end as work_cycle_end_date,

        -- Timestamps
        published_at,
        uploaded_at,
        created_at,
        updated_at,
        deleted_at

        -- Semi-structured data

    from {{ source('deel_public', 'payroll_packages') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
        and {{ filter_out_test_entity_id('legal_entity_id') }}
        and legal_entity_id not in ('70764', '86756', '85357', '84304', '84073', '79350', '73600', '68730', '62505', '95920', '96121', '44091', '55062')
)

select *
from final
