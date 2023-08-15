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
        eorcontractid as eor_contract_id,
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

        -- Numerics
        -- Booleans

        -- Timestamps
        rejectedat as rejected_at,
        uploadedat as uploaded_at,
        published_at,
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

