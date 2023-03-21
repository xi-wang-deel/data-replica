{{
  config(
    materialized = 'view',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with base_month as (
    select distinct date_trunc('month', date) as month
    from {{ ref('dim_date') }}
    where
        date_trunc('month', date) < date_trunc('month', current_date())
),

base_model as (
    select
        dd.month as analyzed_month,
        fc.created_at::date as contract_creation_date,
        fc.effective_date::date as contract_effective_date,
        fc.completion_date::date as contract_completion_date,
        fc.contract_id,
        fc.contract_oid,
        fc.contract_type,
        fc.organization_id,
        fi.invoice_id,
        fi.issued_at::date as invoice_issued_date,
        fi.currency,
        do.name as organization_name,
        round(sum(ifnull(fi.amount,0)), 2) as total_eor_original_amount,
        round(sum(ifnull(fi.amount_usd, 0)), 2) as total_eor_usd_amount,
        sum(iff(hr.type = 'management_fee', hr.total, 0))
        + sum(iff(hr.type in ('other', 'additional_fee')
            and lower(hr.description) in ('extra management fee for local payment', 'management fee'), hr.total, 0)) as original_management_fee
    from
        base_month as dd
    left join
        {{ ref('fact_contracts') }} as fc
        on date_trunc('month', fc.effective_date)::date <= dd.month
        and ifnull(fc.completion_date, current_date()) > dd.month
    left join
        {{ ref('fact_invoices') }} as fi
        on fi.contract_id = fc.contract_id
        and dd.month = date_trunc('month', fi.issued_at)
        and fi.type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    left join
        {{ ref('dim_organization') }} as do
        on do.organization_id = fc.organization_id
     left join
        {{ active_snapshot('hourly_report_snapshot') }} as hr
        on hr.invoice_id = fi.invoice_id
        and (hr.type = 'management_fee'
            or hr.type in ('other', 'additional_fee')
            and lower(hr.description) in ('extra management fee for local payment', 'management fee'))
    where
        fc.contract_type = 'eor'
        and fi.is_paid
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
),

final as (
    select
        bm.analyzed_month,
        bm.contract_creation_date,
        bm.contract_effective_date,
        bm.contract_completion_date,
        bm.contract_id,
        bm.contract_oid,
        bm.contract_type,
        bm.organization_id,
        bm.invoice_id,
        bm.invoice_issued_date,
        bm.currency,
        bm.organization_name,
        bm.total_eor_original_amount,
        bm.total_eor_usd_amount,
        bm.original_management_fee,
        round(bm.original_management_fee / fx.fx_rate, 2) as management_fee_usd,
        case
            when bm.invoice_id is null then 'salary not found'
            else 'salary found'
        end as salary_check,
        case
            when bm.original_management_fee = 0 then 'management fee not found'
            else 'management fee found'
        end as management_fee_check
    from
        base_model as bm
        left join
        {{ ref('int_forex') }} as fx
            on bm.currency = fx.to_currency
            and fx.conversion_date = bm.invoice_issued_date
)

select * from final
