with general_tp_share as (
select
    prospect_company_size,
    date_trunc(month, prospect_created_at)::date as month,
    count(touchpoint_id) as ct_tp,
    count(touchpoint_id) / sum(count(touchpoint_id)) over (partition by month) as ct_tp_ratio
from analytics.dbt_marketing.attribution
where prospect_created_at >= '2023-01-01'
    and prospect_company_size in ('1-50', '51-200', '201-2000', '2000+')
group by 1,2
),

region_tp_share as (
select
    dc.deel_region,
    prospect_company_size,
    date_trunc(month, prospect_created_at)::date as month,
    count(touchpoint_id) as ct_tp,
    count(touchpoint_id) / sum(count(touchpoint_id)) over (partition by dc.deel_region, month) as ct_tp_ratio
from analytics.dbt_marketing.attribution a
left join analytics.dbt.dim_country dc
    on a.prospect_country_name = dc.name
where prospect_created_at >= '2023-01-01'
    and prospect_company_size in ('1-50', '51-200', '201-2000', '2000+')
group by 1,2,3
),

channel_region_tp_share as (
select
    a.utm_medium,
    a.utm_source,
    dc.deel_region,
    prospect_company_size,
    date_trunc(month, prospect_created_at)::date as month,
    count(touchpoint_id) as ct_tp,
    count(touchpoint_id) / sum(count(touchpoint_id)) over (partition by a.utm_medium, a.utm_source, dc.deel_region, month) as ct_tp_ratio
from analytics.dbt_marketing.attribution a
left join analytics.dbt.dim_country dc
    on a.prospect_country_name = dc.name
where prospect_created_at >= '2023-01-01'
    and prospect_company_size in ('1-50', '51-200', '201-2000', '2000+')
group by 1,2,3,4,5
)

select
    p.utm_medium,
    p.utm_source,
    mc.region,
    iff(mc.region in ('nam', 'emea', 'apac', 'latam'), mc.region, 'ww') as region_fix,
    date_trunc(month, p.traffic_date)::date as month,
    coalesce(cr.prospect_company_size, r.prospect_company_size, g.prospect_company_size) as prospect_company_size,
    coalesce(cr.ct_tp_ratio, r.ct_tp_ratio, g.ct_tp_ratio) as comp_size_tp_share,
    sum(p.cost) as total_cost,
    sum(p.cost) * coalesce(cr.ct_tp_ratio, r.ct_tp_ratio, g.ct_tp_ratio) as cost_by_comp_size
from analytics.dbt_marketing.paid_marketing_performance p
left join analytics.dbt_marketing.marketing_campaigns mc
    on p.utm_medium = mc.utm_medium
    and p.utm_source = p.utm_source
    and p.utm_campaign = mc.campaign_join_key
left join channel_region_tp_share cr
    on cr.utm_medium = p.utm_medium
    and cr.utm_source = p.utm_source
    and cr.deel_region = mc.region
    and cr.month = date_trunc(month, p.traffic_date)::date
left join region_tp_share r
    on r.deel_region = mc.region
    and r.month = date_trunc(month, p.traffic_date)::date
left join general_tp_share g
    on date_trunc(month, p.traffic_date)::date = g.month
where p.traffic_date >= '2023-01-01'
group by 1,2,3,4,5,6,7
order by total_cost desc