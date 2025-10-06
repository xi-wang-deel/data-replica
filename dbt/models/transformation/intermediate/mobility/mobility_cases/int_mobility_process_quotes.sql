-- int_mobility_process_quotes

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'quote_id',
    tags = ['hourly', 'mobility']
  )
}}

{% set statuses = ['PENDING_APPROVAL', 'AWAITING_PAYMENT', 'REJECTED'] %}

with status_duration as (
    select
        quote_id,
        {% for status in statuses %}
            sum(case when status = '{{ status }}' then minutes_in_status end) as minutes_in_{{ status }},
        {% endfor %}
        sum(minutes_in_status) as minutes_in_progress
    from {{ ref('int_mobility_quote_stage_duration') }}
    group by 1
),

current_status as (
    select
        quote_id,
        status
    from {{ ref('int_mobility_quote_stage_duration') }}
    where is_current_stage
),

quote_approved_at as (
    select
        quote_id,
        min(updated_at) as approved_at
    from {{ ref('int_mobility_quote_stage_duration') }}
    where status not in ('PENDING_APPROVAL', 'REJECTED', 'REMOVED')
    group by 1
),

final as (
    select
        quotes.quote_id,
        quotes.process_id,
        quotes.invoice_id,
        quotes.created_by,
        ae.name as quote_creation_agent,
        current_status.status,
        quotes.processed_at is not null as is_processed,
        qaa.approved_at is not null as is_approved,
        invoices.is_paid as is_invoice_paid,
        invoices.amount as invoice_amount,
        invoices.amount_usd as invoice_amount_usd,
        quotes.monthly_fee,
        invoices.paid_at,
        quotes.processed_at,
        qaa.approved_at,
        quotes.created_at,
        status_duration.minutes_in_pending_approval,
        status_duration.minutes_in_awaiting_payment,
        status_duration.minutes_in_rejected,
        datediff('minutes', quotes.created_at, invoices.paid_at) as minutes_to_pay,
        datediff('minutes', quotes.created_at, coalesce(quotes.processed_at, current_timestamp)) as minutes_to_process

    from {{ ref('stg_deel_mobility__process_quotes') }} as quotes
        left join {{ ref('int_child_invoices') }} as invoices
            on quotes.invoice_id = invoices.invoice_id
        left join status_duration
            on quotes.quote_id = status_duration.quote_id
        left join current_status
            on quotes.quote_id = current_status.quote_id
        left join {{ ref('int_profile') }} as ae
            on quotes.created_by = ae.profile_uuid
        left join quote_approved_at as qaa
            on quotes.quote_id = qaa.quote_id
)

select *
from final
