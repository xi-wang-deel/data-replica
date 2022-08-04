{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

with events_shield as (
select
    e.event_name,
    e.event_timestamp,
    e.heap_event_id,
    e.parameter_slide_name,
    e.global_parameter_user_id,
    e.global_parameter_profile_id,
    e.global_parameter_account,
    e.heap_domain
from {{ ref('events') }} e
where event_name = 'App - Submit - Deel Shield Pop-up - Book a call'
and heap_domain = 'app.deel.com' -- only prod events
order by global_parameter_user_id
),

shield_msa_and_contracts as (
select
    fc.contract_id as msa_contract_id,
    fc.created_at as msa_contract_created_at,
    fc.client_profile_id,
    dp.user_id,
    fcc.contract_id as contractor_shielded_contract_id,
    fcc.created_at as contractor_shielded_contract_created_at
from {{ ref('fact_contracts') }} fc
    left join {{ ref('fact_contracts') }} fcc on fcc.shield_msa_contract_id = fc.contract_id
    left join {{ ref('dim_profile') }} dp on dp.profile_id = fc.client_profile_id
where fc.contract_type = 'shield_msa'
order by 1, contractor_shielded_contract_created_at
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
    sc.msa_contract_id,
    sc.msa_contract_created_at,
    sc.contractor_shielded_contract_id,
    sc.contractor_shielded_contract_created_at,
    case when sc.msa_contract_created_at >= ep.event_timestamp then sc.msa_contract_id end as shield_msa_contract_after_click
from events_shield ep
    left join shield_msa_and_contracts sc on sc.user_id = ep.global_parameter_user_id

-- Follow up logic for revenue from Deel shield when the need arises
-- select * from ANALYTICS.DBT_REVENUE.FACT_REVENUES fc
--     left join ANALYTICS.DBT_REVENUE.DIM_REVENUE_STREAM rs on rs.REVENUE_STREAM_ID = fc.REVENUE_STREAM_ID
-- where REVENUE_STREAM = 'deelShield'