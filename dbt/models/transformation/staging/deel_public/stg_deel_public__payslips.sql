-- stg_deel_public__payslips.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        id as payslip_id,
        payroll_package_id,
        payroll_event_external_id,
        eorcontractid as eor_contract_id,
        peo_contract_id,
        hris_contract_id,
        employeeid as employee_profile_id,
        global_payroll_details_id,
        global_payroll_contract_id,
        rejectedbyid as rejected_by_user_id,
        uploaderid as uploader_user_id,
        published_by as publisher_user_id,

        -- Strings
        "FROM" as from_date,
        "TO" as to_date,
        file as filename,
        lower(status) as payslip_status,
        rejectreason as rejected_reason,
        payroll_event_external_type,
        ai_approval_logs['matchedOn']::string as ai_approval_matched_on,

        -- Numerics
        -- Booleans
        ai_approval_logs['isValidated']::boolean as is_payslip_ai_validated,

        -- Dates
        schedule_publishing_date::date as payslip_schedule_publishing_date,

        -- Timestamps
        rejectedat::timestamp_ntz as payslip_rejected_at,
        uploadedat::timestamp_ntz as payslip_uploaded_at,
        coalesce(published_at, iff(lower(status) = 'published', updatedat, null))::timestamp_ntz as payslip_published_at, --published_at itself contains multiples nulls
        createdat::timestamp_ntz as payslip_created_at,
        updatedat::timestamp_ntz as payslip_updated_at,
        deletedat::timestamp_ntz as payslip_deleted_at,

        -- Semi structured data
        ai_approval_logs['aiInvalidationReason'] as ai_invalidation_reason,


    from {{ source('deel_public', 'payslips') }}
    where _fivetran_deleted = false
)

select *
from final
