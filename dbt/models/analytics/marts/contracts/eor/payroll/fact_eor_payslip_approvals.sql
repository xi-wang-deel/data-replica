-- fact_eor_payslip_approvals.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        payslip_id,
        approver_user_id,
        contract_oid,
        created_at
    from {{ ref('stg_deel_public__payslip_approvals') }}
)

select *
from final
