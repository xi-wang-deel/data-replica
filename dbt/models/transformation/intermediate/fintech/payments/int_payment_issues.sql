-- int_payment_issues.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payment_issues_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with conversion as (
    select
        conversion_date,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where from_currency = 'USD'
),

payments as (
    select
        t.profile_id,
        p.payment_id,
        p.created_at as payment_created_at,
        p.status as payment_status,
        p.amount as payment_amount,
        p.provider,
        w.country,
        p.currency,
        p.amount / c.fx_rate as payment_amount_usd
    from {{ ref('base_deel_payments__payment') }} as p
        left join {{ ref('stg_deel_public__transactions') }} as t
            on p.client_ref::varchar = t.transaction_id::varchar
        left join {{ ref('stg_deel_public__withdrawal') }} as w
            on p.client_ref::varchar = w.transaction_id::varchar
        left join conversion as c
            on
                p.created_at::date = c.conversion_date
                and p.currency = c.to_currency
),

transactions as (
    select
        t.transaction_id,
        t.public_id,
        t.created_at,
        t.amount,
        t.currency,
        t.amount / c.fx_rate as amount_usd
    from {{ ref('stg_deel_public__transactions') }} as t
        left join conversion as c
            on
                t.created_at::date = c.conversion_date
                and t.currency = c.to_currency
),

next_payments as (
    select
        c.contractor_profile_id,
        min(pc.due_at) as next_client_payment_due_at
    from {{ ref('stg_deel_public__payment_cycle') }} as pc
        left join {{ ref('stg_deel_public__contract') }} as c
            on pc.contract_id = c.contract_id
    where
        pc.due_at between current_date and dateadd('day', 90, current_date)
        and pc.status = 'active'
    group by 1
),

contractor_balances as (
    select
        transaction_id,
        cumulative_sum_amount_usd as balance_usd
    from {{ ref('int_contractor_balances') }}
    where created_at >= '2024-11-01'
),

final as (
    select
        -- IDs
        payment_issues.payment_issue_id,
        payment_issues.payment_id,
        payments.profile_id,
        recalls.transaction_id as recall_transaction_id,
        prov_credit_in.transaction_id as provisional_credit_in_transaction_id,
        prov_credit_out.transaction_id as provisional_credit_out_transaction_id,

        -- Strings
        workbench_tasks.assignee_email,
        payment_issues.status,
        payment_issues.recall_status,
        payments.payment_status,
        payments.country as payment_country,
        payments.currency as payment_currency,
        payments.provider as payment_provider,
        recalls.currency as recall_currency,
        prov_credit_in.currency as provisional_credit_in_currency,
        prov_credit_out.currency as provisional_credit_out_currency,

        -- Numerics
        payments.payment_amount,
        payments.payment_amount_usd,
        recalls.amount as recall_amount,
        recalls.amount_usd as recall_amount_usd,
        prov_credit_in.amount as provisional_credit_in_amount,
        prov_credit_in.amount_usd as provisional_credit_in_amount_usd,
        abs(prov_credit_out.amount) as provisional_credit_out_amount,
        abs(prov_credit_out.amount_usd) as provisional_credit_out_amount_usd,
        contractor_balances.balance_usd as balance_usd_after_provisional_credit_out,

        -- Booleans
        payment_issues.is_eligible_for_provisional_credit,

        -- Dates

        -- Timestamps
        payment_issues.created_at,
        payments.payment_created_at,
        recalls.created_at as recall_created_at,
        prov_credit_in.created_at as provisional_credit_in_created_at,
        prov_credit_out.created_at as provisional_credit_out_created_at,
        next_payments.next_client_payment_due_at

        -- Semi-structured data

    from {{ ref('stg_deel_payments__payment_issues') }} as payment_issues
        left join {{ ref('int_ops_workbench_tasks') }} as workbench_tasks
            on workbench_tasks.source_id = payment_issues.payment_issue_id
        left join payments
            on payment_issues.payment_id = payments.payment_id
        left join transactions as recalls
            on payment_issues.recall_in_tx_uuid = recalls.public_id
        left join transactions as prov_credit_in
            on payment_issues.provisional_credit_in_tx_uuid = prov_credit_in.public_id
        left join transactions as prov_credit_out
            on payment_issues.provisional_credit_out_tx_uuid = prov_credit_out.public_id
        left join next_payments
            on payments.profile_id = next_payments.contractor_profile_id
        left join contractor_balances
            on prov_credit_out.transaction_id = contractor_balances.transaction_id
)

select *
from final
