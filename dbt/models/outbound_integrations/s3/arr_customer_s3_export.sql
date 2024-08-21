{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_daily']
) }}

with cte_total as (
    select
        coalesce(organization_id::varchar, 'NULL') as organization_id,
        round(sum(arr_in_usd)) as arr_in_usd
    from analytics.dbt_revenue.fact_revenues
    where to_char(revenue_date, 'YYYY-MM') = to_char(current_date() - interval '1 month', 'YYYY-MM')
    group by 1 order by 2 desc
)

select
    row_number()
        over (order by organization_id desc) as row_num,
    organization_id,
    case
        when arr_in_usd > 1000000 then '$' || round(arr_in_usd / 1000000, 2) || 'M'
        when arr_in_usd > 1000 then '$' || round(arr_in_usd / 1000, 2) || 'K'
        else '$' || arr_in_usd::text
    end as arr_in_usd

from cte_total
