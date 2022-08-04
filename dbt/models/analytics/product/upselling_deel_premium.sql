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
--where event_name = 'App - Submit - Deel Shield Pop-up - Book a call'
where (event_name = 'App - Click - Upselling - Show me' and parameter_slide_name = 'deel-premium')
and heap_domain = 'app.deel.com' -- only prod events
order by global_parameter_user_id
)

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
    dep.guaran_created_at,
    case when guaran_created_at <= event_timestamp then 1 else 0 end as contract_after_click,
    case when guaran_created_at >= event_timestamp and assessment = 'APPROVED' then 1 else 0 end as premium_contract_after_click
from events_premium ep
left join {{ ref('dim_profile') }} dp
    on dp.user_id = ep.global_parameter_user_id
left join {{ ref('fact_contracts') }} fc
    on fc.client_profile_id = dp.profile_id
left join {{ ref('deel_premium') }} dep
    on dep.contract_id = fc.contract_id
order by global_parameter_user_id

--additional query for DP revenue when we have a Deel premium contract available
-- select
--     fr.REVENUE_DATE,
--     dp.USER_ID,
--     fr.PROFILE_ID,
--     fr.CONTRACT_ID,
--     fr.INVOICE_ID,
--     fr.TRANSACTION_ID,
--     fr.revenue_in_usd,
--     drs.REVENUE_STREAM
-- from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
-- left join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM drs on drs.REVENUE_STREAM_ID = fr.REVENUE_STREAM_ID
-- left join ANALYTICS.DBT_POSTGRES_RDS.DIM_PROFILE dp on dp.PROFILE_ID = fr.PROFILE_ID
-- where drs.REVENUE_STREAM = 'deelPremium'
-- order by USER_ID,PROFILE_ID,CONTRACT_ID,REVENUE_DATE