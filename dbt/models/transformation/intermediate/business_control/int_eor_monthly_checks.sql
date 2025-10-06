-- int_eor_monthly_checks.sql

{{
  config(
    materialized = 'table',
    schema = 'business_control',
    tags = ['daily', 'business_control'],
) }}

with invoices_contracts as (
    select
        fi.invoice_id,
        fi.conversion_rate as invoice_fx_rate,
        fi.issued_at::date as invoice_issued_date,
        fi.paid_at::date as invoice_paid_date,
        fi.currency,
        fc.created_at::date as contract_creation_date,
        fc.effective_date::date as contract_effective_date,
        fc.expected_end_date::date as contract_completion_date,
        fc.contract_id,
        fc.contract_oid,
        fc.status as contract_status,
        fc.organization_id,
        sum(coalesce(fi.amount, 0)) as total_eor_original_amount,
        sum(coalesce(fi.amount_usd, 0)) as total_eor_usd_amount
    from
        {{ ref('int_child_invoices') }} as fi
        left join
            {{ ref('int_contracts') }} as fc
            on
                fi.contract_id = fc.contract_id
                and fc.contract_type = 'eor'
    where
        fi.is_paid
        and fi.type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by all
),

mgmt_fee as (
    select
        invoice_id,
        sum(total) as original_management_fee,
        sum(total_usd) as management_fee_usd
    from {{ ref('int_hourly_report') }}
    where (
        type = 'management_fee'
        or type in ('other', 'additional_fee')
        and lower(description) in ('extra management fee for local payment', 'management fee')
    )
    group by 1
),

base_model as (
    select
        date_trunc('month', dd.date) as analyzed_month,
        fc.contract_creation_date,
        fc.contract_effective_date,
        fc.contract_completion_date,
        te.eor_id,
        de.eor_type,
        de.country,
        dc.deel_region,
        te.exclusivity_end,
        fc.invoice_fx_rate,
        fc.contract_id,
        fc.contract_oid,
        te.termination_type,
        te.eor_management_commission,
        fc.contract_status,
        fc.organization_id,
        fc.invoice_id,
        fc.invoice_issued_date,
        fc.invoice_paid_date,
        fc.currency,
        do.name as organization_name,
        te.management_fee_usd as contract_mgmt_fee,
        max(fc.total_eor_original_amount) as total_eor_original_amount,
        max(fc.total_eor_usd_amount) as total_eor_usd_amount,
        min(pc.start_at)::date as payment_cycle_start,
        max(pc.end_at)::date as payment_cycle_end
    from
        {{ ref('int_date') }} as dd
        left join
            invoices_contracts as fc
            on
                date_trunc('month', fc.invoice_issued_date) = analyzed_month
                and (
                    date_trunc('month', fc.contract_effective_date) <= analyzed_month
                    and greatest(coalesce(fc.contract_completion_date, current_date()), fc.invoice_issued_date) >= analyzed_month
                )
        left join
            {{ ref('base_organization') }} as do
            on fc.organization_id = do.organization_id
        left join
            {{ ref('int_eor_contracts') }} as te
            on fc.contract_id = te.contract_id
        left join
            {{ ref('int_eors') }} as de
            on te.eor_id = de.eor_id
        left join {{ ref('stg_seeds_countries') }} as dc
            on de.country = dc.alpha_2
        left join {{ ref('stg_deel_public__payment_cycle') }} as pc
            on
                fc.contract_id = pc.contract_id
                and fc.invoice_issued_date between pc.start_at and pc.end_at
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['bm.analyzed_month','bm.contract_id', 'bm.invoice_id']) }} as unique_key,
        bm.analyzed_month,
        bm.contract_creation_date,
        bm.contract_effective_date,
        bm.contract_completion_date,
        bm.contract_id,
        bm.contract_oid,
        bm.contract_status,
        bm.eor_type,
        bm.country,
        bm.deel_region,
        bm.organization_id,
        bm.invoice_id,
        bm.invoice_issued_date,
        bm.invoice_paid_date,
        bm.exclusivity_end,
        bm.invoice_fx_rate,
        bm.payment_cycle_start,
        bm.payment_cycle_end,
        bm.currency,
        bm.eor_management_commission,
        bm.organization_name,
        bm.termination_type,
        bm.total_eor_original_amount,
        bm.total_eor_usd_amount,
        mf.original_management_fee,
        coalesce(bm.contract_mgmt_fee, 0) as contract_mgmt_fee,
        mf.management_fee_usd as payment_management_fee_usd,
        mf.original_management_fee / bm.invoice_fx_rate as invoice_management_fee_usd,
        case
            when bm.analyzed_month >= bm.exclusivity_end then round(payment_management_fee_usd - contract_mgmt_fee, 2)
            else 0
        end as mgmt_fee_impact_usd,
        case
            when bm.invoice_id is null then 'salary not found'
            else 'salary found'
        end as salary_check,
        case
            when mf.original_management_fee = 0 then 'management fee not found'
            else 'management fee found'
        end as management_fee_check,
        case
            when
                mf.original_management_fee > 0
                and ((mf.original_management_fee / fx.fx_rate) - bm.contract_mgmt_fee) > 0 then 'fx up'
            when
                mf.original_management_fee > 0
                and ((mf.original_management_fee / fx.fx_rate) - bm.contract_mgmt_fee) < 0 then 'fx down'
            when
                mf.original_management_fee > 0
                and ((mf.original_management_fee / fx.fx_rate) - bm.contract_mgmt_fee) = 0 then 'no fx impact'
            when mf.original_management_fee = 0 then 'management fee not found'
        end as payment_fx_check,
        case
            when
                mf.original_management_fee > 0
                and ((mf.original_management_fee / bm.invoice_fx_rate) - bm.contract_mgmt_fee) > 0 then 'fx up'
            when
                mf.original_management_fee > 0
                and ((mf.original_management_fee / bm.invoice_fx_rate) - bm.contract_mgmt_fee) < 0 then 'fx down'
            when
                mf.original_management_fee > 0
                and ((mf.original_management_fee / bm.invoice_fx_rate) - bm.contract_mgmt_fee) = 0 then 'no fx impact'
            when mf.original_management_fee = 0 then 'management fee not found'
        end as invoice_fx_check,
        case
            when
                date_trunc('month', bm.contract_completion_date) = dateadd(month, +1, bm.analyzed_month)
                and bm.termination_type = 'RESIGNATION' then 'Future Resignation'
            when
                date_trunc('month', bm.contract_completion_date) = dateadd(month, +1, bm.analyzed_month)
                and (
                    bm.termination_type = 'NORMAL'
                    or bm.termination_type is null
                ) then 'Future Termination'
            when
                date_trunc('month', bm.contract_completion_date) < bm.analyzed_month
                and bm.termination_type = 'RESIGNATION' then 'Prior Resignation'
            when
                date_trunc('month', bm.contract_completion_date) < bm.analyzed_month
                and (
                    bm.termination_type = 'NORMAL'
                    or bm.termination_type is null
                ) then 'Prior Termination'
            when
                date_trunc('month', bm.contract_effective_date) < bm.analyzed_month
                and date_trunc('month', coalesce(bm.contract_completion_date, '9999-12-01')) > bm.analyzed_month then 'Effective'
            when date_trunc('month', greatest(bm.contract_creation_date, bm.contract_effective_date)) = bm.analyzed_month then 'New'
            when
                date_trunc('month', bm.contract_completion_date) = bm.analyzed_month
                and bm.termination_type = 'RESIGNATION' then 'Resigned'
            when
                date_trunc('month', bm.contract_completion_date) <= bm.analyzed_month
                and (
                    bm.termination_type = 'NORMAL'
                    or bm.termination_type is null
                ) then 'Terminated'
        end as contract_category
    from
        base_model as bm
        left join
            {{ ref('int_forex') }} as fx
            on
                bm.currency = fx.to_currency
                and bm.invoice_paid_date = fx.conversion_date
        left join
            mgmt_fee as mf
            on bm.invoice_id = mf.invoice_id
)

select * from final
