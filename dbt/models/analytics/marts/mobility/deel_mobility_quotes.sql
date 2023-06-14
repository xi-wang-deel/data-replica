-- deel_mobility_quotes.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'quote_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        q.quote_id,
        c.contract_oid,
        q.invoice_id,
        q.status,
        q.process_type,
        q.description,
        q.note,
        q.monthly_fee,
        q.quote_processed_at,
        q.quote_accepted_at,
        q.created_at,
        q.updated_at
    from
        {{ ref('stg_deel_mobility__quote') }} as q
        left join
            {{ ref('stg_deel_mobility__contracts') }} as c
                on c.id = q.contract_id

)

select *
from final
