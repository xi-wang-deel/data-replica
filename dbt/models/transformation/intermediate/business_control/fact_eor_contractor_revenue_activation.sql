-- fact_eor_contractor_revenue_activation.sql
{{
  config(
    materialized = 'view',
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with revenue as (
    select
        date_trunc('month', revenue_date) as month,
        case
            when revenue_stream_id = 9 then 'EOR' else 'Contractor'
        end as revenue_classification,
        contract_id,
        sum(revenue_in_usd) as total_revenue_usd
    from {{ ref('fact_revenues') }}
    where revenue_stream_id in (9, 28, 29)
    group by 1, 2, 3
    having total_revenue_usd > 0
),

final as (
    select
        revenue.month,
        revenue.revenue_classification,
        revenue.contract_id,
        revenue.total_revenue_usd,
        case
            when past_month.month is null
                and revenue.month is not null then 'activated'
            when revenue.month is not null
                and next_month.month is null then 'deactivated'
            when past_month.month is not null
                and revenue.month is not null then 'no_activation_flag'
        end as activation_flag
    from revenue
    left join revenue as past_month
        on revenue.contract_id = past_month.contract_id
        and revenue.month = dateadd(month, +1, past_month.month)
    left join revenue as next_month
        on revenue.contract_id = next_month.contract_id
        and revenue.month = dateadd(month, -1, next_month.month)
)

select *
from final
