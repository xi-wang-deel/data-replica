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
        pp.id as payroll_package_id,
        pp.legal_entity_id,
        pp.uploader_id,
        pp.rejecter_id,
        pp.payroll_event_id,
        pp.payroll_event_external_id,
        pp.payroll_event_external_reference,
        pp.payroll_event_external_type,
        pp.icp_id,
        pp.customer_deliverable_id,

        -- Strings
        pp.description,
        pp.country,
        pp.package_type,
        pp.file,
        pp.ai_extraction_summary,
        pp.publish_comment,
        pp.correction_reason,
        pp.upload_status,
        pp.discrepancy_reason,

        -- Numerics
        pp.number_of_employees,
        pp.number_of_payslips,

        -- Booleans
        pp.is_correction,
        pp.synced_payslips_with_sftp,

        -- Dates
        pp.work_cycle_start as work_cycle_start_date,
        pp.work_cycle_end as work_cycle_end_date,

        -- Timestamps
        pp.published_at,
        pp.uploaded_at,
        pp.created_at,
        pp.updated_at,
        pp.deleted_at

        -- Semi-structured data

    from {{ source('deel_public', 'payroll_packages') }} as pp
        left join {{ ref('bad_entities_data') }} as be
            on pp.legal_entity_id = be.entity_id

    where
        pp._fivetran_deleted = false
        and pp.deleted_at is null
        and {{ filter_out_test_entity_id('pp.legal_entity_id') }}
        and be.entity_id is null
)

select *
from final
