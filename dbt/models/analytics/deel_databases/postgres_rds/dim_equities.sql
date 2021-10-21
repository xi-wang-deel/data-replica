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
    e.status,
    e.amount,
    e.stocks_number,
    e.created_at
from
     {{active_snapshot('equities_snapshot')}} as e
     join {{active_snapshot('profile_snapshot')}} as p
         on e.contractor_profile_id = p.profile_id
where
     p.email not like '%letsdeel.com'
     and deleted_at is null