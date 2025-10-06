-- base_deel_payments__payment_transactions

{{ config(
    materialized = 'table',
    schema = 'deel_payments',
    tags = ['hourly']
) }}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

agent_profile_events as (
    select
        pe.payload['paymentsTransactionId']::number as payments_transaction_id,
        min(
            case
                when
                    pe.payload['present'] in ('completed', 'in_progress', 'skipped', 'pending') or pe.type = 'payments.transaction.linked'
                    then pe.created_at
            end
        ) as first_status_change_by_agent_timestamp,
        max(case when pe.payload['present'] = 'completed' or pe.type = 'payments.transaction.linked' then pe.created_at end)
            as status_changed_by_agent_to_completed_timestamp,
        max(case when pe.payload['present'] = 'in_progress' then pe.created_at end) as status_changed_by_agent_to_in_progress_timestamp,
        max(case when pe.payload['present'] = 'skipped' then pe.created_at end) as status_changed_by_agent_to_skipped_timestamp,
        max(case when pe.payload['present'] = 'pending' then pe.created_at end) as status_changed_by_agent_to_pending_timestamp,
        count(distinct iff(pe.type = 'payments.transaction.linked', pe.profile_event_id, null)) as count_reviewed_by_admin_profile_events
    from {{ ref('stg_deel_public__profile_events') }} as pe
    where
        pe.payload['paymentsTransactionId'] is not null
        and pe.actor_type = 'AdminAgent'
        and pe.type in ('payments.transaction.linked', 'payments.transaction.review_status_changed')
    group by 1
),

reconciliation_profile_events as (
    select
        pe.payload['paymentsTransactionId']::number as payments_transaction_id,
        count(distinct pe.profile_event_id) as count_total_profile_events
    from {{ ref('stg_deel_public__profile_events') }} as pe
    where
        pe.payload['paymentsTransactionId'] is not null
        and pe.type = 'payments.transaction.linked'
    group by 1
),

payments_transaction_info as (
    select
        pti.payments_transaction_id,
        pti.organization_id,
        pti.payment_type,
        pti.review_status,
        max(iff(
            pti.payment_type = 'client_payment'
            and pti.allocation_status in ('UNALLOCATED', 'PARTIALLY_ALLOCATED')
            and t.created_at > '2024-01-01', true, false
        ))
            over (partition by pti.organization_id) as is_org_to_be_allocated_since_2024 --True if the org has at least 1 payment transaction id to be allocated since 2024
    from {{ ref('stg_deel_admin__payments_transaction_info') }} as pti
        left join {{ ref('stg_deel_payments__transaction') }} as t
            on pti.payments_transaction_id = t.payment_transaction_id
),

final as (
    select
        -- IDs
        t.payment_transaction_id,

        -- Strings
        t.provider,
        t.provider_ref,
        t.type,
        t.account,
        t.currency,
        t.description,
        to_varchar(t.data) as data,
        pti.payment_type,
        pti.review_status,

        -- Numerics
        t.amount,
        iff(t.currency = 'USDC', 1, cs.fx_rate) as fixerio_rate,
        t.amount / fixerio_rate as amount_usd,
        datediff(minute, t.created_at, ape.first_status_change_by_agent_timestamp) / 60 as hours_to_first_status_change_by_agent,
        datediff(minute, t.created_at, ape.status_changed_by_agent_to_completed_timestamp) / 60 as hours_to_completed_by_agent,

        -- Booleans
        iff(hours_to_first_status_change_by_agent >= 12, true, false) as is_first_status_change_duration_sla_breached,
        iff(hours_to_completed_by_agent >= 24, true, false) as is_completed_duration_sla_breached,
        -- Logic provided by payments dev team —> it looks at two points:
        -- a) legacy approach used mostly before September 2024 —> 0 profile events because transaction was linked via reconciliation tool
        -- b) new approach where on/after September 2024 —> transaction was fully manually reconciled with invoice(s)
        coalesce(rpe.count_total_profile_events, 0) = 0
        or (ape.count_reviewed_by_admin_profile_events = rpe.count_total_profile_events and ape.count_reviewed_by_admin_profile_events > 0)
            as is_manually_reviewed,
            -- Custom logic that helps identify transactions that were partially reconciled manually with invoices
        ape.count_reviewed_by_admin_profile_events != rpe.count_total_profile_events
        and ape.count_reviewed_by_admin_profile_events > 0 as is_partially_manually_reviewed,
        pti.is_org_to_be_allocated_since_2024,
        -- Dates

        -- Timestamps
        t.created_at,
        ape.first_status_change_by_agent_timestamp,
        ape.status_changed_by_agent_to_completed_timestamp,
        ape.status_changed_by_agent_to_in_progress_timestamp,
        ape.status_changed_by_agent_to_skipped_timestamp,
        ape.status_changed_by_agent_to_pending_timestamp

        -- Semi-structured data
    from
        {{ ref('stg_deel_payments__transaction') }} as t
        left join conversion as cs
            on
                t.created_at::date = cs.conversion_date
                and t.currency = cs.to_currency
        left join payments_transaction_info as pti
            on t.payment_transaction_id = pti.payments_transaction_id
        left join agent_profile_events as ape
            on t.payment_transaction_id = ape.payments_transaction_id
        left join reconciliation_profile_events as rpe
            on t.payment_transaction_id = rpe.payments_transaction_id

)

select *
from final
