-- deel_mobility_process_quotes.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'quote_id',
    tags = ['hourly']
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
    from
        {{ ref('int_deel_mobility__quote_stage_duration') }}
    group by
        1
),

current_status as (
    select
        quote_id,
        status
    from
        {{ ref('int_deel_mobility__quote_stage_duration') }}
    where
        is_current_stage
),

final as (
    select
        quotes.quote_id,
        current_status.status,
        quotes.processed_at is not null as is_processed,
        quotes.invoice_id,
        invoices.is_paid as is_invoice_paid,
        invoices.amount as invoice_amount,
        invoices.amount_usd as invoice_amount_usd,
        invoices.paid_at,
        quotes.process_id,
        quotes.processed_at,
        quotes.created_at,
        status_duration.minutes_in_pending_approval,
        status_duration.minutes_in_awaiting_payment,
        status_duration.minutes_in_rejected,
        datediff('minutes', quotes.created_at, invoices.paid_at) as minutes_to_pay,
        datediff('minutes', quotes.created_at, coalesce(quotes.processed_at, current_timestamp)) as minutes_to_process

    from
        {{ ref('stg_deel_mobility__process_quotes') }} as quotes
        left join {{ ref('base_invoices') }} as invoices
            on quotes.invoice_id = invoices.invoice_id
        left join status_duration
            on quotes.quote_id = status_duration.quote_id
        left join current_status
            on quotes.quote_id = current_status.quote_id
)

select *
from final
