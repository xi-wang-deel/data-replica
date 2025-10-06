-- fact_payslip_approvals.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        pa.unique_key,
        pa.payslip_id,
        pa.approver_user_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        pa.created_at

        -- Semi-structured data

    from {{ ref('stg_deel_public__payslip_approvals') }} as pa
        inner join {{ ref('stg_deel_public__payslips') }} as p
            on pa.payslip_id = p.payslip_id
    where p.payslip_deleted_at is null
)

select *
from final
