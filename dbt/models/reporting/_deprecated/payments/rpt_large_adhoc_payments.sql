-- rpt_large_adhoc_payments.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    full_refresh = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['risky_payments'],
    enabled = false

) }}

with enriched_contracts as (
    select
        fc.contract_id,
        fc.contract_oid,
        fc.worker_name as employee_or_contractor_name,
        fc.job_title_name as job_title,
        do.name as organization_name,
        fc.contract_country as employment_country,
        fc.contract_type_group,
        fc.compensation_currency as currency,
        fc.status as contract_status,
        fc.created_at,
        fc.effective_date,
        fc.admin_dash_link
    from
        {{ ref('int_contracts') }} as fc
        left join {{ ref('dim_organization') }} as do
            on fc.organization_id = do.organization_id
    where
        fc.status not in ('user_cancelled', 'cancelled', 'completed', 'rejected')
        and fc.is_active_now = true
),

final as (
    select
        pr.one_off_payment_id,
        ec.contract_id,
        pr.contract_oid,
        ec.employee_or_contractor_name,
        ec.job_title,
        ec.organization_name,
        ec.employment_country,
        ec.contract_type_group,
        'eor_adjustment' as payment_type,
        ear.status as payment_status,
        ear.amount_usd,
        ear.created_at,
        ec.admin_dash_link,
        current_timestamp(2) as inserted_at
    from
        {{ ref('eor_offcycle_payroll_requests') }} as pr
        left join {{ ref('eor_adjustment_requests') }} as ear
            on pr.one_off_payment_id = ear.one_off_payment_id
        left join enriched_contracts as ec
            on pr.contract_oid = ec.contract_oid
    where ear.amount_usd > 40000
)

select *
from final
{% if is_incremental() %}
    where created_at > (select max(created_at) from {{ this }})
{% endif %}
