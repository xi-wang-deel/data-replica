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
        published_by,

        -- Strings
        "FROM" as from_date,
        "TO" as to_date,
        file as filename,
        lower(status) as status,
        rejectreason as rejected_reason,
        payroll_event_external_type,

        -- Numerics
        -- Booleans

        -- Dates
        schedule_publishing_date::date as schedule_publishing_date,

        -- Timestamps
        rejectedat as rejected_at,
        uploadedat as uploaded_at,
        coalesce(published_at, iff(lower(status) = 'published', updatedat, null)) as published_at, --published_at itself contains multiples nulls
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at

        -- Semi structured data

    from {{ source('deel_public', 'payslips') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final

