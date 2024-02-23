-- rpt_unrealized_vs_realized_revenue_monthly.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['monthly']
  )
}}

with final as (
    select *
    from {{ ref('rpt_unrealized_vs_realized_revenue') }}
    --     {% if is_incremental() %}
    --         where date_trunc('month', current_date) > (select max(month) from {{ this }})
    --     {% endif %}
)

select * from final
