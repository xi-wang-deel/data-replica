-- int_mobility_quote_stage_duration.sql

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'unique_key',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['updates.quote_id', 'updates.status', 'updates.updated_at']) }} as unique_key,
        updates.quote_id,
        updates.status,
        row_number() over (partition by updates.quote_id order by updates.updated_at desc) = 1 as is_current_stage,
        updates.updated_at,
        lag(updates.status, 1) over (partition by updates.quote_id order by updates.updated_at desc) as next_status,
        lag(updates.updated_at, 1) over (partition by updates.quote_id order by updates.updated_at desc) as next_status_updated_at,
        datediff('minutes', updates.updated_at, coalesce(next_status_updated_at, coalesce(invoices.paid_at, current_timestamp))) as minutes_in_status
    from {{ ref('stg_deel_mobility__quote_status_updates') }} as updates
        left join {{ ref('stg_deel_mobility__process_quotes') }} as quotes
            on updates.quote_id = quotes.quote_id
        left join {{ ref('int_child_invoices') }} as invoices
            on quotes.invoice_id = invoices.invoice_id
)

select * from final
qualify row_number() over (partition by unique_key order by updated_at desc) = 1
