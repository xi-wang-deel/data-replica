-- stg_deel_public__payslip_approvals.sql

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
        {{ dbt_utils.generate_surrogate_key(['payslipid', 'approverid', 'createdat']) }} as unique_key,
        payslipid as payslip_id,
        approverid as approver_user_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        createdat as created_at
        -- Semi-structured data

    from {{ source('deel_public', 'payslipapprovals') }}
    where
        _fivetran_deleted = false
        and deletedat is null
)

select *
from final
