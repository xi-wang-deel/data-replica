-- base_payment_transactions.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['payments', 'hourly', 'transform']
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
        min(case when pe.payload['present'] in ('completed', 'in_progress', 'skipped', 'pending') or pe.type = 'payments.transaction.linked' then pe.created_at end) as first_status_change_by_agent_timestamp,
        max(case when pe.payload['present'] = 'completed' or pe.type = 'payments.transaction.linked' then pe.created_at end) as status_changed_by_agent_to_completed_timestamp,
        max(case when pe.payload['present'] = 'in_progress' then pe.created_at end) as status_changed_by_agent_to_in_progress_timestamp,
        max(case when pe.payload['present'] = 'skipped' then pe.created_at end) as status_changed_by_agent_to_skipped_timestamp,
        max(case when pe.payload['present'] = 'pending' then pe.created_at end) as status_changed_by_agent_to_pending_timestamp
    from {{ ref('stg_deel_public__profile_events') }} pe
    where pe.payload['paymentsTransactionId'] is not null
        and pe.actor_type = 'AdminAgent'
        and pe.type in ('payments.transaction.linked', 'payments.transaction.review_status_changed')
    group by 1
)

select
    t.payment_transaction_id,
    t.provider,
    t.provider_ref,
    t.type,
    t.account,
    (t.amount * -1) as amount,
    t.currency,
    t.description,
    to_varchar(t.data) as data,
    t.created_at,
    cs.fx_rate as fixerio_rate,
    apti.payment_type,
    apti.review_status,
    pe.first_status_change_by_agent_timestamp,
    pe.status_changed_by_agent_to_completed_timestamp,
    pe.status_changed_by_agent_to_in_progress_timestamp,
    pe.status_changed_by_agent_to_skipped_timestamp,
    pe.status_changed_by_agent_to_pending_timestamp,
    datediff(minute, t.created_at, pe.first_status_change_by_agent_timestamp) / 60 as hours_to_first_status_change_by_agent,
    iff(hours_to_first_status_change_by_agent >= 12, true, false) as is_first_status_change_duration_sla_breached,
    datediff(minute, t.created_at, pe.status_changed_by_agent_to_completed_timestamp) / 60 as hours_to_completed_by_agent,
    iff(hours_to_completed_by_agent >= 24, true, false) as is_completed_duration_sla_breached
from
    {{ ref('stg_deel_payments__transaction') }} as t
    left join conversion as cs
        on t.created_at::date = cs.conversion_date
        and t.currency = cs.to_currency
    left join {{ ref('stg_deel_admin__payments_transaction_info') }} apti
        on apti.payments_transaction_id = t.payment_transaction_id
    left join agent_profile_events pe
        on pe.payments_transaction_id = t.payment_transaction_id
