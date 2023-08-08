-- dim_equities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with equities as (
    select *
    from {{ ref('stg_deel_public__equities') }}
),

profiles as (
    select *
    from {{ ref('stg_deel_public__profile') }}
    where email not like '%letsdeel.com'
),

teams as (
    select *
    from {{ ref('stg_deel_public__teams') }}
),

final as (
    select
        e.equity_id,
        e.client_profile_id as client_id,
        e.contractor_profile_id as contractor_id,
        e.contract_id,
        e.team_id,
        t.organization_id,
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
        equities as e
        join profiles as p
            on e.client_profile_id = p.profile_id
        left join teams as t
            on t.team_id = e.team_id
)

select *
from final
