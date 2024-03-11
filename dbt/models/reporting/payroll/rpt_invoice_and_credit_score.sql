-- rpt_invoice_and_credit_score.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['bi_daily']
) }}

-- CTE for deposit held calculation
with deposit_held_entity as (
    select
        i.organization_id,
        dl.legal_entity_id,
        round(sum(dl.invoice_amount_usd_todays_fx_rate), 2) as sum_deposit_held_usd_entity
    from {{ ref('deposit_liabilities') }} as dl
        left join {{ ref('fact_invoices') }} as i
            on dl.invoice_id = i.invoice_id
    where dl.type = 'eor'
    group by i.organization_id, dl.legal_entity_id
),

deposit_held_org as (
    select
        i.organization_id,
        round(sum(dl.invoice_amount_usd_todays_fx_rate), 2) as sum_deposit_held_usd_org
    from {{ ref('deposit_liabilities') }} as dl
        left join {{ ref('fact_invoices') }} as i
            on dl.invoice_id = i.invoice_id
    where dl.type = 'eor'
    group by i.organization_id
),

-- CTE to calculate average days to pay invoice per organization
avg_pay_date_per_invoice as (
    select
        parent.organization_id,
        child.recipient_legal_entity_id,
        child.invoice_id as child_invoice_id,
        round(datediff('hour', child.issued_at, coalesce(child.paid_at, child.processed_at)) / 24, 1) as day_diff
    from {{ ref('fact_invoices') }} as child
        left join {{ ref('fact_invoices') }} as parent
            on child.parent_invoice_id = parent.invoice_id
    where
        parent.is_paid = true
        and child.is_parent_invoice = false
        and child.is_eor_invoice = true
        and parent.paid_at::date >= '2023-01-01'
    group by all
    having day_diff >= 0
),

avg_days_pay_entity as (
    select
        organization_id,
        recipient_legal_entity_id,
        round(avg(day_diff), 1) as average_days_to_pay_entity,
        round(max(day_diff), 1) as max_days_to_pay_entity
    from avg_pay_date_per_invoice
    group by organization_id, recipient_legal_entity_id
),

avg_days_pay_org as (
    select
        organization_id,
        round(avg(day_diff), 1) as average_days_to_pay_org,
        round(max(day_diff), 1) as max_days_to_pay_org
    from avg_pay_date_per_invoice
    group by organization_id
),

/* CTE to count and the value in USD of the overdue EOR invoice per entity.
   Each metric will be split into two: the invoice is overdue now (paid date is null)
    and the invoice has been overdue any time (payment date after the due date)
 */
prep_invoice_overdue_entity as (
    select
        child.recipient_legal_entity_id,
        child.invoice_id,
        child.amount_usd,
        coalesce(child.paid_at, child.processed_at) is null as is_overdue_now,
        coalesce(child.paid_at, child.processed_at) > child.due_date as has_been_overdue,
        round(datediff('hour', child.due_date, coalesce(child.paid_at, child.processed_at)) / 24, 1) as overdue_day_diff
    from {{ ref('fact_invoices') }} as child
        left join {{ ref('fact_invoices') }} as parent
            on child.parent_invoice_id = parent.invoice_id
    where
        child.is_parent_invoice = false
        and child.is_eor_invoice = true
        and parent.paid_at::date >= '2023-01-01'
),

invoice_overdue_entity as (
    select
        ovn.recipient_legal_entity_id,
        -- is_overdue_now = true measures
        sum(iff(ovn.is_overdue_now = true, ovn.amount_usd, 0)) as total_amount_eor_overdue_now_invoices_entity,
        count(distinct iff(ovn.is_overdue_now = true, ovn.invoice_id, null)) as count_eor_overdue_now_invoices_entity,
        max(iff(ovn.is_overdue_now = true, ovn.overdue_day_diff, 0)) as max_eor_overdue_now_invoice_days_entity,

        -- has_been_overdue = true measures
        sum(iff(hbo.has_been_overdue = true, hbo.amount_usd, 0)) as total_amount_eor_overdue_invoices_entity,
        count(distinct iff(hbo.has_been_overdue = true, hbo.invoice_id, null)) as count_eor_overdue_invoices_entity,
        max(iff(hbo.has_been_overdue = true, hbo.overdue_day_diff, 0)) as max_eor_overdue_invoice_days_entity

    from prep_invoice_overdue_entity as ovn --ovn = overdue_now
        left join prep_invoice_overdue_entity as hbo --hbo = has been overdue
            on ovn.recipient_legal_entity_id = hbo.recipient_legal_entity_id
    group by 1
),

/* CTE to calculate count of payroll cycle.
   Count of payment cycle and count of contract are
    equals to count of payroll cycle since the relationship is 1:1:1
 */

monthly_payroll_entity as (
    select
        i.organization_id,
        i.recipient_legal_entity_id,
        count(distinct iff(hr.deleted_at is null, hr.payment_cycle_id, null)) as count_payroll_entity
    from {{ ref('fact_invoices') }} as i
        left join {{ ref('fact_hourly_report') }} as hr
            on i.invoice_id = hr.invoice_id
        left join {{ ref('fact_payment_cycle') }} as pc
            on hr.payment_cycle_id = pc.payment_cycle_id
    where i.is_eor_invoice = true
    group by all
    having count_payroll_entity > 1
),

monthly_payroll_org as (
    select
        i.organization_id,
        count(distinct iff(hr.deleted_at is null, hr.payment_cycle_id, null)) as count_payroll_org
    from {{ ref('fact_invoices') }} as i
        left join {{ ref('fact_hourly_report') }} as hr
            on i.invoice_id = hr.invoice_id
        left join {{ ref('fact_payment_cycle') }} as pc
            on hr.payment_cycle_id = pc.payment_cycle_id
    where i.is_eor_invoice = true
    group by all
    having count_payroll_org > 1
),

organization as (
    select
        organization_id,
        name as organization_name,
        total_eor_overdue_invoices_amount as total_eor_overdue_invoices_amount_org,
        count_eor_overdue_invoices as count_eor_overdue_invoices_org
    from {{ ref('dim_organization') }}
    where
        is_churn = false
        and is_fake_org = false
),

credit_score as (
    select
        legal_entity_id,
        credit_score as credit_score_entity,
        credit_limit_currency,
        insurance_buyer_id,
        insurance_amount as insurance_amount_entity,
        credit_limit as credit_limit_entity
    from {{ ref('stg_deel_public__legal_entity_credit_scores') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['mpe.organization_id', 'mpe.recipient_legal_entity_id']) }} as unique_key,
        mpe.organization_id,
        mpe.recipient_legal_entity_id as legal_entity_id,
        cs.insurance_buyer_id,

        -- Strings
        o.organization_name,
        cs.credit_score_entity,
        cs.credit_limit_currency,

        -- Numerics
        o.count_eor_overdue_invoices_org,
        o.total_eor_overdue_invoices_amount_org,
        ioe.total_amount_eor_overdue_now_invoices_entity,
        ioe.count_eor_overdue_now_invoices_entity,
        ioe.total_amount_eor_overdue_invoices_entity,
        ioe.count_eor_overdue_invoices_entity,
        dhe.sum_deposit_held_usd_entity,
        dho.sum_deposit_held_usd_org,
        adpe.average_days_to_pay_entity,
        adpe.max_days_to_pay_entity,
        adpo.average_days_to_pay_org,
        adpo.max_days_to_pay_org,
        ioe.max_eor_overdue_now_invoice_days_entity,
        ioe.max_eor_overdue_invoice_days_entity,
        mpe.count_payroll_entity,
        mpo.count_payroll_org,
        cs.credit_limit_entity,
        cs.insurance_amount_entity

        -- Booleans

        -- Dates

        -- Timestamps

    from monthly_payroll_entity as mpe
        left join monthly_payroll_org as mpo
            on mpe.organization_id = mpo.organization_id
        left join organization as o
            on mpe.organization_id = o.organization_id
        left join deposit_held_entity as dhe
            on
                mpe.recipient_legal_entity_id = dhe.legal_entity_id
                and mpe.organization_id = dhe.organization_id
        left join deposit_held_org as dho
            on mpe.organization_id = dho.organization_id
        left join avg_days_pay_entity as adpe
            on
                mpe.recipient_legal_entity_id = adpe.recipient_legal_entity_id
                and mpe.organization_id = adpe.organization_id
        left join avg_days_pay_org as adpo
            on mpe.organization_id = adpo.organization_id
        left join credit_score as cs
            on mpe.recipient_legal_entity_id = cs.legal_entity_id
        left join invoice_overdue_entity as ioe
            on mpe.recipient_legal_entity_id = ioe.recipient_legal_entity_id
)

select *
from final
