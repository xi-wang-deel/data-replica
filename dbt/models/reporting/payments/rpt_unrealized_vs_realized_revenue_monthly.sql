-- rpt_unrealized_vs_realized_revenue_monthly.sql

{{ config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key='unique_key',
    schema = 'payments',
    enabled = false,
    tags = ['daily']
  )
}}

with final as (
    select *
    from {{ ref('rpt_unrealized_vs_realized_revenue') }}

    {% if is_incremental() %}
        where date_trunc('month', current_date) >= (select max(month) from {{ this }})
    {% endif %}
)

select * from final
