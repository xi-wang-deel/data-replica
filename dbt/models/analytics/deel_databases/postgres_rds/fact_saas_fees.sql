{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select
    t.saasfees_id as saas_fees_id,
    t.contract_id,
    t.team_id,
    t.organization_id,
    t.profile_id,
    t.type,
    t.amount,
    t.reason_for_trial,
    t.trial_end_at,
    case
        when t.amount = 49.00 and t.type = 'per_contract' then 'Standard'
        when t.amount = 25.00 and t.type = 'per_contract' then 'Startup Pricing'
        when t.amount = 35.00 and t.type = 'per_contract' and datediff('month',t.created_at, t.trial_end_at) = 12 then 'YC W21'
        when t.amount = 35.00 and t.type = 'per_contract' and datediff('month',t.created_at, t.trial_end_at) = 6 then 'YC Alumni'
        when t.type = 'per_equipment' then null
        else 'Custom'
    end as pricing_type,
    te.deel_fee_percent,
    case
        when t.type = 'per_contract' then concat('$', t.amount, '/month/contract')
        when t.type = 'flat' then concat(t.amount, '/month')
        when t.type = 'free' then 'Free'
    end as saas_fee_pricing,
    t.created_at,
    t.updated_at,
    t.deleted_at
from
     {{ active_snapshot('saasfees_snapshot') }} as t
left join {{ active_snapshot('teams_snapshot') }} as te
    on te.team_id = t.team_id
