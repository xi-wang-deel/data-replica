{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

select 
    con.id,
    con.created_at,
    con.email,
    split_part(split_part(con.email, '@', 2), '.', 1) domain,
    con.name,
    con.country,
    case
        when cu.contractor_id is not null then 1
        else 0
    end as is_deel_card_user,
    cu.created_at as got_deel_card_at
from 
    {{ref ('public_profiles') }} con
    left join {{ref ('cards_users') }} cu
        on cu.contractor_id = con.id
where con.profile_type = 'contractor'
