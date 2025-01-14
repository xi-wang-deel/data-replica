-- rpt_accounting_invoice_events.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['daily']
) }}

with invoice_events as (
    select
        ie.invoice_event_id,
        iff(ie.status != 'WAITING', true, false) as is_processed,
        i.paid_at,
        i.issued_at
    from {{ ref('stg_netsuite_deel__invoice_events') }} as ie
        inner join {{ ref('stg_deel_public__invoice') }} as i
            on ie.invoice_id = i.invoice_oid
)

select *
from invoice_events
