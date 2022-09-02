{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

with events_premium as (
select
    event_name,
    event_timestamp,
    heap_event_id,
    parameter_slide_name,
    global_parameter_user_id,
    global_parameter_profile_id,
    global_parameter_account,
    heap_domain
from {{ ref('events') }}
where (event_name = 'App - Click - Upselling - Show me' and parameter_slide_name = 'deel-premium')
and heap_domain = 'app.deel.com' -- only prod events
order by global_parameter_user_id
),

premium_contracts as (
select
    -- it is checking for every click for every contract
    ep.event_name,
    ep.heap_event_id,
    ep.event_timestamp,
    ep.parameter_slide_name,
    ep.global_parameter_user_id,
    ep.global_parameter_profile_id,
    ep.global_parameter_account,
    ep.heap_domain,
    dep.contract_id,
    dep.assessment,
    dep.plan,
    dep.deel_premium_activated_at,
    case when dep.deel_premium_activated_at >= ep.event_timestamp then dep.contract_id end as premium_contract_after_click,
    case when premium_contract_after_click is not null then datediff(min,ep.event_timestamp,dep.deel_premium_activated_at) end as date_diff
from events_premium ep
left join {{ ref('dim_profile') }} dp
    on dp.user_id = ep.global_parameter_user_id
left join {{ ref('fact_contracts') }} fc
    on fc.client_profile_id = dp.profile_id
left join {{ ref('deel_premium') }} dep
    on dep.contract_id = fc.contract_id
),

revenue_attribution as (
-- we will a new row for each new revenue transaction, with duplicated data for everything else despite revenue
    --in Looker we will be counting distinct values
select
    pc.contract_id,
    fr.revenue_date,
    fr.revenue_in_usd
from premium_contracts pc
left join {{ ref('fact_revenues') }} fr on fr.contract_id = pc.contract_id and pc.premium_contract_after_click is not null
left join {{ ref('dim_revenue_stream') }} drs on drs.revenue_stream_id = fr.revenue_stream_id
where drs.revenue_stream = 'deelPremium'
and pc.date_diff <= 43200 -- for contracts which converted in 30 days
)

select
    pc.event_name,
    pc.heap_event_id,
    pc.event_timestamp,
    pc.parameter_slide_name,
    pc.global_parameter_user_id,
    pc.global_parameter_profile_id,
    pc.global_parameter_account,
    pc.heap_domain,
    pc.contract_id,
    pc.assessment,
    pc.plan,
    pc.deel_premium_activated_at,
    pc.premium_contract_after_click,
    ra.revenue_date,
    ra.revenue_in_usd
from premium_contracts pc
left join revenue_attribution ra on ra.contract_id = pc.contract_id