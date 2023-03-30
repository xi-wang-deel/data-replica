{{
  config(
    materialized = 'table',
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with invoices_contracts as (
    select
        fi.invoice_id,
        fi.fx_rate as invoice_fx_rate,
        fi.issued_at::date as invoice_issued_date,
        fi.paid_at::date as invoice_paid_date,
        fi.currency,
        fc.created_at::date as contract_creation_date,
        fc.effective_date::date as contract_effective_date,
        fc.completion_date::date as contract_completion_date,
        fc.contract_id,
        fc.contract_oid,
        fc.status as contract_status,
        fc.organization_id,
        round(sum(ifnull(fi.amount,0)), 2) as total_eor_original_amount,
        round(sum(ifnull(fi.amount_usd, 0)), 2) as total_eor_usd_amount
    from
        {{ ref('fact_invoices') }} as fi
    left join
        {{ ref('fact_contracts') }} as fc
        on fc.contract_id = fi.contract_id
        and fc.contract_type = 'eor'
    where
        fi.is_paid
        and fi.type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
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
        hr.description as invoice_description,
        te.exclusivity_end,
        fc.invoice_fx_rate,
        fc.contract_id,
        fc.contract_oid,
        te.termination_type,
        fc.contract_status,
        fc.organization_id,
        fc.invoice_id,
        fc.invoice_issued_date,
        fc.invoice_paid_date,
        pc.start_at::date as payment_cycle_start,
        pc.end_at::date as payment_cycle_end,
        fc.currency,
        do.name as organization_name,
        te.management_fee_usd as contract_mgmt_fee,
        fc.total_eor_original_amount,
        fc.total_eor_usd_amount,
        sum(iff(hr.type = 'management_fee', hr.total, 0))
        + sum(iff(hr.type in ('other', 'additional_fee')
            and lower(hr.description) in ('extra management fee for local payment', 'management fee'), hr.total, 0)) as original_management_fee
    from
        {{ ref('dim_date') }} as dd
    left join
        invoices_contracts as fc
        on date_trunc('month', fc.invoice_issued_date) = analyzed_month
        and (date_trunc('month', fc.contract_effective_date) <= analyzed_month
            and greatest(ifnull(fc.contract_completion_date, current_date()), fc.invoice_issued_date) >= analyzed_month)
    left join
        {{ ref('dim_organization') }} as do
        on do.organization_id = fc.organization_id
     left join
        {{ active_snapshot('hourly_report_snapshot') }} as hr
        on hr.invoice_id = fc.invoice_id
        and (hr.type = 'management_fee'
            or hr.type in ('other', 'additional_fee')
            and lower(hr.description) in ('extra management fee for local payment', 'management fee'))
     left join
        {{ ref('fact_eor_contracts') }} as te
        on te.contract_id = fc.contract_id
    left join
        {{ ref('dim_eors') }} as de
        on te.eor_id = de.eor_id
    left join {{ ref('dim_country') }} as dc
        on dc.alpha_2 = de.country
    left join {{ active_snapshot('payment_cycle_snapshot') }} as pc
        on pc.contract_id = fc.contract_id
        and fc.invoice_issued_date between pc.start_at and pc.end_at

    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26
),

final as (
    select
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
        bm.invoice_description,
        bm.exclusivity_end,
        bm.invoice_fx_rate,
        bm.payment_cycle_start,
        bm.payment_cycle_end,
        bm.currency,
        bm.organization_name,
        bm.termination_type,
        bm.total_eor_original_amount,
        bm.total_eor_usd_amount,
        bm.original_management_fee,
        ifnull(bm.contract_mgmt_fee,0) as contract_mgmt_fee,
        round(bm.original_management_fee / fx.fx_rate, 2) as payment_management_fee_usd,
        round(bm.original_management_fee / bm.invoice_fx_rate, 2) as invoice_management_fee_usd,
        case
            when bm.analyzed_month >= bm.exclusivity_end then round(payment_management_fee_usd - contract_mgmt_fee, 2)
            else 0 end as mgmt_fee_impact_usd,
        case
            when bm.invoice_id is null then 'salary not found'
            else 'salary found'
        end as salary_check,
        case
            when bm.original_management_fee = 0 then 'management fee not found'
            else 'management fee found'
        end as management_fee_check,
        case
            when bm.original_management_fee > 0
                and ((bm.original_management_fee / fx.fx_rate) - bm.contract_mgmt_fee) > 0 then 'fx up'
            when bm.original_management_fee > 0
                and ((bm.original_management_fee / fx.fx_rate) - bm.contract_mgmt_fee) < 0 then 'fx down'
            when bm.original_management_fee > 0
                and ((bm.original_management_fee / fx.fx_rate) - bm.contract_mgmt_fee) = 0 then 'no fx impact'
            when bm.original_management_fee = 0 then 'management fee not found'
        end as payment_fx_check,
        case
            when bm.original_management_fee > 0
                and ((bm.original_management_fee / bm.invoice_fx_rate) - bm.contract_mgmt_fee) > 0 then 'fx up'
            when bm.original_management_fee > 0
                and ((bm.original_management_fee / bm.invoice_fx_rate) - bm.contract_mgmt_fee) < 0 then 'fx down'
            when bm.original_management_fee > 0
                and ((bm.original_management_fee / bm.invoice_fx_rate) - bm.contract_mgmt_fee) = 0 then 'no fx impact'
            when bm.original_management_fee = 0 then 'management fee not found'
        end as invoice_fx_check,
        case
            when date_trunc('month', bm.contract_completion_date) = dateadd(month, +1, bm.analyzed_month)
                 and bm.termination_type = 'RESIGNATION' then 'Future Resignation'
            when date_trunc('month', bm.contract_completion_date) = dateadd(month, +1, bm.analyzed_month)
                 and (bm.termination_type = 'NORMAL'
                    or bm.termination_type is null) then 'Future Termination'
             when date_trunc('month', bm.contract_completion_date) < bm.analyzed_month
                 and bm.termination_type = 'RESIGNATION' then 'Prior Resignation'
            when date_trunc('month', bm.contract_completion_date) < bm.analyzed_month
                 and (bm.termination_type = 'NORMAL'
                    or bm.termination_type is null) then 'Prior Termination'
            when date_trunc('month', bm.contract_effective_date) < bm.analyzed_month
                 and date_trunc('month', ifnull(bm.contract_completion_date, '9999-12-01')) > bm.analyzed_month then 'Effective'
            when date_trunc('month', greatest(bm.contract_creation_date, bm.contract_effective_date)) = bm.analyzed_month then 'New'
            when date_trunc('month', bm.contract_completion_date) = bm.analyzed_month
                 and bm.termination_type = 'RESIGNATION' then 'Resigned'
            when date_trunc('month', bm.contract_completion_date) <= bm.analyzed_month
                 and (bm.termination_type = 'NORMAL'
                    or bm.termination_type is null) then 'Terminated'
            end as contract_category
    from
        base_model as bm
        left join
        {{ ref('int_forex') }} as fx
            on bm.currency = fx.to_currency
            and fx.conversion_date = bm.invoice_paid_date
)

select * from final
