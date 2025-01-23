-- fact_mobility_process_quotes

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'quote_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        quote_id,
        process_id,
        invoice_id,

        created_by,
        quote_creation_agent,
        status,

        invoice_amount,
        invoice_amount_usd,
        monthly_fee,
        minutes_to_pay,
        minutes_to_process,
        minutes_in_pending_approval,
        minutes_in_awaiting_payment,
        minutes_in_rejected,

        is_invoice_paid,
        is_processed,

        processed_at,
        created_at

    from {{ ref('int_mobility_process_quotes') }}
)

select * from final
