-- rpt_mobility_deel_vs_legalpad_revenue.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    tags = ['daily', 'mobility']
) }}

with final as (
    select
        (revenues.transaction_id::varchar) as transaction_id,
        r_streams.revenue_stream,
        'Closed Won' as stage_name,
        'Deel' as accounting_type,
        revenues.sales_revenue_date,
        revenues.revenue_in_usd
    from
        {{ ref('fact_revenues') }} as revenues
        left join {{ ref('dim_revenue_stream') }} as r_streams
            on revenues.revenue_stream_id = r_streams.revenue_stream_id
    where
        revenues.revenue_stream_id in (38, 39)

    union all

    select
        opportunity_id,
        'legalpadVisas' as revenue_stream,
        stage_name,
        'Legalpad' as accounting_type,
        mr_entered_stage_date_booked,
        amount
    from
        {{ ref('legalpad_salesforce_model') }}
    where
        stage_name in ('Closed Won', 'Booked', 'Churned')
)

select *
from
    final
