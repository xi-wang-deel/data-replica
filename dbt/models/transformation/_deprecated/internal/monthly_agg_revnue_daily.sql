{{ config(
    materialized = "incremental",
    schema = "internal_metrics",
    tags = ["daily"],
    unique_key = "daily_unique_key",
    on_schema_change = "sync_all_columns",
    enabled = false
) }}

with cte_agg as (
select 
    sum(revenue_in_usd) as total_revenue_usd,
    to_char(revenue_date,'YYYY-MM') as rev_month,
    revenue_stream_id
from {{ ref('fact_revenues') }}
{% if is_incremental() %}
    where (current_date > (select max(ingestion_date) from {{ this }}) 
    )
    {% endif %}
group by rev_month, revenue_stream_id

)

select 
    current_date as ingestion_date,
    total_revenue_usd,
    rev_month,
    revenue_stream_id,
{{ dbt_utils.generate_surrogate_key(['ingestion_date', 'rev_month']) }} as daily_unique_key
from cte_agg


