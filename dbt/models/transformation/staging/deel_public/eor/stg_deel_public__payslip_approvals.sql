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
        {{ dbt_utils.generate_surrogate_key(['payslipid', 'approverid', 'createdat']) }} as unique_key,
        payslipid as payslip_id,
        approverid as approver_user_id,
        oid as contract_oid,
        createdat as created_at,
        null as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'payslipapprovals') }}
    where
        _fivetran_deleted = false
)

select *
from final
