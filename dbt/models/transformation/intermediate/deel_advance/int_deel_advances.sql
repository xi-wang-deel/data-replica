-- int_deel_advances.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_advance',
    tags = ['hourly', 'fintech']
  )
}}

{% set grace_period_in_days = 14 %}

with repayments as (
    select
        adv.advance_id,
        sum(abs(t.amount)) as repayment_amount,
        count(distinct t.repayment_id) as repayments_count,
        sum(abs(iff(r.advance_external_repayment_id is not null, t.amount, 0))) as external_repayment_amount,
        count(distinct iff(r.advance_external_repayment_id is not null, t.repayment_id, null)) as external_repayments_count,
        sum(abs(iff(r.advance_external_repayment_id is null, t.amount, 0))) as internal_repayment_amount,
        count(distinct iff(r.advance_external_repayment_id is null, t.repayment_id, null)) as internal_repayments_count
    from
        {{ ref('stg_deel_public__advances') }} as adv
        left join {{ ref('int_transactions') }} as t
            on
                adv.advance_id = t.advance_id
                and t.transaction_type = 'pay_out'
        left join {{ ref('stg_deel_public__repayments') }} as r
            on
                adv.advance_id = r.advance_id
                and t.repayment_id = r.repayment_id
    group by 1
),

withdrawals as (
    select
        advance_id,
        created_at
    from {{ ref('int_transactions') }}
    where
        transaction_type = 'pay_in'
        and advance_id is not null
    qualify row_number() over (partition by advance_id order by created_at asc) = 1

),

revenue as (
    select
        advance_id,
        sum(amount_usd) as fx_revenue_usd
    from {{ ref('rev_fx_advance_fee') }}
    where advance_id is not null
    group by 1
),

advance_timestamps as (
    select
        id as advance_id,
        min(case when status = 'overdue' then updatedat end) as first_overdue_at, -- This is redundant, since we have due_date already. but we want to track the overdue status...
        min(case when status = 'paid' then settledat end) as first_settled_at
    from {{ ref('deel_public__advances_snapshot') }}
    group by 1
),

advances_repaid_by_failed_invoices as (
    select
        advance_id,
        failed_transaction_ids,
        failed_invoice_ids
    from {{ ref('int_deel_advances_repaid_by_failed_invoices') }}
),

advances_decorated as (
    select
        adv.advance_id,
        adv.root_advance_id,
        adv.contract_id,
        adv.profile_id,
        adv.automation_rule_id,

        adv.status,
        adv.approval_required_reason,
        adv.limit_version,
        adv.tos_version,
        adv.exchange_currency,

        adv.advance_amount,
        adv.discount_amount,
        adv.discount_rate,
        adv.purchased_amount,
        adv.limit_amount,
        adv.exchange_amount,
        adv.exchange_rate,

        adv.created_at,
        adv.pending_at,
        adv.updated_at,
        adv.agreed_at,
        adv.approved_at,
        adv.settled_at,
        adv.declined_at,
        adv.due_date,

        at.first_overdue_at,
        at.first_settled_at,
        at.first_overdue_at is not null as has_been_overdue,
        at.first_settled_at is not null as has_been_paid,
        case
            when at.first_settled_at is not null then to_date(at.first_settled_at)
            else to_date(current_date())
        end as settled_or_current_date,
        case
            when adv.approved_at is not null and adv.pending_at is null then 'auto_approved'
            when adv.approved_at is not null and adv.pending_at is not null then 'manual_approval'
        end as approval_type,
        case
            when adv.advance_amount <= 50 then '1. 0-50'
            when adv.advance_amount <= 500 then '2. 51-500'
            when adv.advance_amount <= 1000 then '3. 501-1000'
            when adv.advance_amount <= 2500 then '4. 1001-2500'
            when adv.advance_amount <= 5000 then '5. 2501-5000'
            else '7. 5000+'
        end as advance_amount_bucket,
        div0(adv.advance_amount, adv.limit_amount) as out_of_limit_pct,
        case
            when out_of_limit_pct < 0.25 then '1. <25%'
            when out_of_limit_pct < 0.5 then '2. 25-49%'
            when out_of_limit_pct < 0.75 then '3. 50-74%'
            when out_of_limit_pct < 1 then '4. 75-99%'
            when out_of_limit_pct >= 1 then '5. 100%'
        end as out_of_limit_bucket,
        case
            when datediff('day', adv.created_at, current_date()) > 30 then ' 30 days +'
            else to_char(adv.created_at, 'yyyy-mm-dd')
        end as created_date_category, --Column for back-office cleanliness dashboard
        iff(
            adv.approved_at is not null and adv.status != 'declined',
            case
                when adv.status in ('paid', 'lost') then adv.status
                when adv.status = 'active' then 'in progress'
                when datediff('day', adv.due_date, settled_or_current_date) <= 30 then 'overdue'
                when datediff('day', adv.due_date, settled_or_current_date) > 30 then 'probably lost'
            end,
            'not approved/declined'
        ) as custom_status,
        datediff('day', current_timestamp(), adv.due_date) as days_until_due,
        iff(
            adv.approved_at is not null
            and adv.status not in ('declined', 'new'), row_number() over (partition by adv.profile_id order by adv.approved_at asc), null
        ) as approved_advance_index,
        iff(
            adv.approved_at is not null
            and adv.status not in ('declined', 'new')
            and adv.discount_amount > 0
            and adv.advance_amount > 50, row_number() over (partition by adv.profile_id order by adv.approved_at asc), null
        ) as paid_advance_index,
        case when adv.status = 'paid' then datediff('day', adv.due_date, adv.settled_at) end as days_to_repay_against_due_date,
        case when adv.status = 'overdue' then datediff('day', to_date(adv.due_date), current_date()) > {{ grace_period_in_days }} end
            as is_overdue_for_over_2_days,
        case
            when adv.status = 'paid' then (datediff('day', to_date(adv.due_date), to_date(adv.settled_at)) <= {{ grace_period_in_days }})
            when adv.status = 'lost' then false
            when adv.status = 'overdue' and datediff('day', to_date(adv.due_date), current_date()) > {{ grace_period_in_days }} then false
        end as is_paid_within_grace_period,
        case
            when
                adv.status not in ('declined', 'new')
                then datediff('day', to_date(adv.due_date), to_date(settled_or_current_date)) <= {{ grace_period_in_days }}
        end as is_within_grace_period,
        row_number() over (partition by adv.profile_id order by adv.created_at) as advance_touch_index
    from {{ ref('stg_deel_public__advances') }} as adv
        left join advance_timestamps as at
            on adv.advance_id = at.advance_id
),

final as (
    select
        -- IDs
        adv.advance_id,
        adv.root_advance_id,
        adv.contract_id,
        adv.profile_id as contractor_id,
        adv.automation_rule_id,

        -- Strings
        adv.status,
        adv.approval_required_reason,
        adv.limit_version,
        adv.tos_version,
        adv.approval_type,
        adv.advance_amount_bucket,
        adv.out_of_limit_bucket,
        adv.created_date_category,
        adv.custom_status,
        adv.exchange_currency,

        -- Numerics
        adv.advance_amount,
        adv.discount_amount,
        adv.discount_rate,
        adv.purchased_amount,
        adv.limit_amount,
        adv.out_of_limit_pct,
        adv.days_until_due,
        adv.approved_advance_index,
        adv.paid_advance_index,
        adv.days_to_repay_against_due_date,
        case when adv.status = 'paid' then datediff('day', w.created_at, adv.settled_at) end as days_to_repay_against_withdrawn_date,
        coalesce(rep.repayment_amount, 0) as repayment_amount,
        coalesce(rep.repayments_count, 0) as repayments_count,
        coalesce(rep.external_repayment_amount, 0) as external_repayment_amount,
        coalesce(rep.external_repayments_count, 0) as external_repayments_count,
        coalesce(rep.internal_repayment_amount, 0) as internal_repayment_amount,
        coalesce(rep.internal_repayments_count, 0) as internal_repayments_count,
        rev.fx_revenue_usd,
        adv.exchange_amount,
        adv.exchange_rate,

        -- Booleans
        adv.is_overdue_for_over_2_days,
        adv.has_been_overdue,
        adv.has_been_paid,
        adv.is_paid_within_grace_period,
        adv.is_within_grace_period,
        adv.approved_advance_index = 1 as is_new_advance_user,
        adv.paid_advance_index = 1 as is_new_paying_advance_user,
        adv.advance_touch_index = 1 as is_first_advance_touch,
        arbfi.advance_id is not null and adv.has_been_paid as is_repaid_with_failed_invoice,

        -- Dates
        adv.settled_or_current_date,

        -- Timestamps
        adv.created_at,
        adv.pending_at,
        adv.updated_at,
        adv.agreed_at,
        adv.approved_at,
        adv.settled_at,
        adv.declined_at,
        adv.due_date,
        adv.first_overdue_at,
        adv.first_settled_at,
        w.created_at as withdrawn_at,

        -- Semi-structured data
        arbfi.failed_transaction_ids,
        arbfi.failed_invoice_ids
    from
        advances_decorated as adv
        left join repayments as rep
            on adv.advance_id = rep.advance_id
        left join withdrawals as w
            on adv.advance_id = w.advance_id
        left join revenue as rev
            on adv.advance_id = rev.advance_id
        left join advances_repaid_by_failed_invoices as arbfi
            on adv.advance_id = arbfi.advance_id
)

select *
from final
