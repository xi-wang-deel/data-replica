-- rpt_invoice_and_credit_score.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

/* CTE for deposit held calculation
    at entity and org level
 */
with base_invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_payment_statements'),
        ref('int_credit_notes'),
        ref('int_refund_statements')
    ]) }}
),

children_invoices as (
    select *
    from base_invoices
    where is_parent_invoice = false
),

parent_invoices as (
    select *
    from base_invoices
    where is_parent_invoice = true
),

deposit_held_entity as (
    select
        i.organization_id,
        dl.legal_entity_id,
        round(sum(dl.invoice_amount_usd_todays_fx_rate), 2) as sum_deposit_held_usd_entity
    from {{ ref('deposit_liabilities') }} as dl
        left join base_invoices as i
            on dl.invoice_id = i.invoice_id
    where dl.type = 'eor'
    group by i.organization_id, dl.legal_entity_id
),

deposit_held_org as (
    select
        i.organization_id,
        round(sum(dl.invoice_amount_usd_todays_fx_rate), 2) as sum_deposit_held_usd_org
    from {{ ref('deposit_liabilities') }} as dl
        left join base_invoices as i
            on dl.invoice_id = i.invoice_id
    where dl.type = 'eor'
    group by i.organization_id
),

/* CTE to calculate average days to pay invoice per organization
    at entity and org level
 */
avg_pay_date_per_invoice as (
    select
        parent.organization_id,
        child.recipient_legal_entity_id,
        child.invoice_id as child_invoice_id,
        child.parent_invoice_id as child_parent,
        parent.invoice_id as parent_invoice_id,
        parent.is_paid,
        atts.is_eor_invoice,
        round(datediff('hour', child.issued_at, coalesce(child.paid_at, child.processed_at)) / 24, 1) as day_diff
    from children_invoices as child
        left join parent_invoices as parent
            on child.parent_invoice_id = parent.invoice_id
        left join {{ ref('int_invoice_attributes') }} as atts
            on child.invoice_id = atts.invoice_id
    where
        parent.is_paid = true
        and atts.is_eor_invoice = true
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
    from children_invoices as child
        left join parent_invoices as parent
            on child.parent_invoice_id = parent.invoice_id
        left join {{ ref('int_invoice_attributes') }} as atts
            on child.invoice_id = atts.invoice_id
    where
        child.is_parent_invoice = false
        and atts.is_eor_invoice = true
),

invoice_overdue_entity as (
    select
        ovn.recipient_legal_entity_id,

        -- is_overdue_now = true measures
        sum(iff(ovn.is_overdue_now = true, ovn.amount_usd, 0)) as total_amount_eor_overdue_now_invoices_entity,
        count(distinct iff(ovn.is_overdue_now = true, ovn.invoice_id, null)) as count_eor_overdue_now_invoices_entity,
        max(iff(ovn.is_overdue_now = true, ovn.overdue_day_diff, 0)) as max_days_eor_overdue_now_invoices_entity,

        -- has_been_overdue = true measures
        sum(iff(hbo.has_been_overdue = true, hbo.amount_usd, 0)) as total_amount_eor_overdue_invoices_entity,
        count(distinct iff(hbo.has_been_overdue = true, hbo.invoice_id, null)) as count_eor_overdue_invoices_entity,
        max(iff(hbo.has_been_overdue = true, hbo.overdue_day_diff, 0)) as max_days_eor_overdue_invoices_entity

    from prep_invoice_overdue_entity as ovn --ovn = overdue_now
        left join prep_invoice_overdue_entity as hbo --hbo = has been overdue
            on
                ovn.recipient_legal_entity_id = hbo.recipient_legal_entity_id
                and ovn.invoice_id = hbo.invoice_id
    group by ovn.recipient_legal_entity_id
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
    from base_invoices as i
        left join {{ ref('fact_hourly_report') }} as hr
            on i.invoice_id = hr.invoice_id
        left join {{ ref('fact_payment_cycle') }} as pc
            on hr.payment_cycle_id = pc.payment_cycle_id
        left join {{ ref('int_invoice_attributes') }} as atts
            on i.invoice_id = atts.invoice_id
    where atts.is_eor_invoice = true
    group by all
    having count_payroll_entity > 1
),

monthly_payroll_org as (
    select
        i.organization_id,
        count(distinct iff(hr.deleted_at is null, hr.payment_cycle_id, null)) as count_payroll_org
    from base_invoices as i
        left join {{ ref('fact_hourly_report') }} as hr
            on i.invoice_id = hr.invoice_id
        left join {{ ref('fact_payment_cycle') }} as pc
            on hr.payment_cycle_id = pc.payment_cycle_id
        left join {{ ref('int_invoice_attributes') }} as atts
            on i.invoice_id = atts.invoice_id
    where atts.is_eor_invoice = true
    group by all
    having count_payroll_org > 1
),

/*
    CTEs to bring organization name and legal entity name
 */
organization as (
    select
        organization_id,
        name as organization_name
    from {{ ref('dim_organization') }}
),

entity as (
    select
        legal_entity_id,
        legal_entity_name,
        credit_score as credit_score_entity,
        credit_limit_currency,
        insurance_buyer_id,
        insurance_amount as insurance_amount_entity,
        credit_limit as credit_limit_entity
    from {{ ref('dim_legal_entity') }}
),

/*
    Final query joining all CTEs
 */
final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['mpe.organization_id', 'mpe.recipient_legal_entity_id']) }} as unique_key,
        mpe.organization_id,
        mpe.recipient_legal_entity_id as legal_entity_id,
        le.insurance_buyer_id,

        -- Strings
        o.organization_name,
        le.legal_entity_name,
        le.credit_score_entity,
        le.credit_limit_currency,

        -- Numerics
        sum(ioe.total_amount_eor_overdue_now_invoices_entity)
            over (partition by mpe.organization_id order by 1)
            as total_amount_eor_overdue_now_invoices_org,
        sum(ioe.count_eor_overdue_now_invoices_entity) over (partition by mpe.organization_id order by 1) as count_eor_overdue_now_invoices_org,
        ioe.total_amount_eor_overdue_now_invoices_entity,
        ioe.count_eor_overdue_now_invoices_entity,
        sum(ioe.total_amount_eor_overdue_invoices_entity) over (partition by mpe.organization_id order by 1) as total_amount_eor_overdue_invoices_org,
        sum(ioe.count_eor_overdue_invoices_entity) over (partition by mpe.organization_id order by 1) as count_eor_overdue_invoices_org,
        ioe.total_amount_eor_overdue_invoices_entity,
        ioe.count_eor_overdue_invoices_entity,
        dhe.sum_deposit_held_usd_entity,
        dho.sum_deposit_held_usd_org,
        adpe.average_days_to_pay_entity,
        adpe.max_days_to_pay_entity,
        adpo.average_days_to_pay_org,
        adpo.max_days_to_pay_org,
        max(ioe.max_days_eor_overdue_now_invoices_entity) over (partition by mpe.organization_id order by 1) as max_days_eor_overdue_now_invoices_org,
        max(ioe.max_days_eor_overdue_invoices_entity) over (partition by mpe.organization_id order by 1) as max_days_eor_overdue_invoices_org,
        ioe.max_days_eor_overdue_now_invoices_entity,
        ioe.max_days_eor_overdue_invoices_entity,
        mpe.count_payroll_entity,
        mpo.count_payroll_org,
        le.credit_limit_entity,
        le.insurance_amount_entity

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
        left join invoice_overdue_entity as ioe
            on mpe.recipient_legal_entity_id = ioe.recipient_legal_entity_id
        left join entity as le
            on mpe.recipient_legal_entity_id = le.legal_entity_id
)

select *
from final
