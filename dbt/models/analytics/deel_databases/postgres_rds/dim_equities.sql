{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

select
    e.equity_id,
    e.client_profile_id as client_id,
    e.contractor_profile_id as contractor_id,
    e.contract_id,
    e.team_id,
    org.organization_id,
    org.name as company_name,
    e.legal_entity_id,
    e.entity_name,
    e.currency,
    e.status,
    e.amount,
    e.stocks_number,
    e.created_at,
    e.granted_at,
    e.vesting_started_at,
    e.vesting_total_months,
    e.vesting_cliff_months
from
    {{ active_snapshot('equities_snapshot') }} as e
    join {{ active_snapshot('profile_snapshot') }} as p
        on e.client_profile_id = p.profile_id
    left join {{ active_snapshot('organization_profile_snapshot') }} as op
        on op.profile_id = p.profile_id
    left join {{ active_snapshot('organizations_snapshot') }} as org
        on org.organization_id = op.organization_id
where
    p.email not like '%letsdeel.com'


