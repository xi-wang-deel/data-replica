{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

with unique_contract_creator_ids as (
    select distinct creator_profile_id
    from {{ ref('fact_contracts') }}
)

select
    ps.profile_id as contract_creator_id,
    ps.created_at,
    ps.email,
    split_part(split_part(ps.email, '@', 2), '.', 1) as domain,
    case
        when split_part(split_part(ps.email, '@', 2), '.', 1)
            in
            ('gmail',
            'letsdeel',
            'yahoo',
            'aol',
            'googlemail',
            'protonmail',
            'outlook',
            'hotmail',
            'mail',
            'heymail',
            'qq')
            then 'private_domain'
        else 'professional_domain'
    end as domain_type,
    ps.name,
    ps.country as country_code
from
    {{ active_snapshot('profile_snapshot') }} ps
    join unique_contract_creator_ids ucci
        on ucci.creator_profile_id = ps.profile_id

