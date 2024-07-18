-- fact_contract_tags

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform']
) }}

select
    et.id,
    et.updated_at,
    et.contract_id,
    et.creator_id,
    et.tag_id,
    et.created_at,
    t.name as tag_name,
    t.description as tag_description,
    u.email as creator_email

from {{ ref('stg_deel_public__entity_tags') }} as et
    left join {{ ref('stg_deel_public__tags') }} as t on et.tag_id = t.id
    left join {{ ref('stg_deel_public__users') }} as u on et.creator_id = u.user_id
where et.contract_id is not null
