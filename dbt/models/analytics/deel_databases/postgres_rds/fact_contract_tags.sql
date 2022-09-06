{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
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

from {{ active_snapshot('entity_tags_snapshot') }} et
left join {{ active_snapshot('tags_snapshot') }} t on et.tag_id = t.id
left join {{ active_snapshot('user_snapshot') }} u on u.user_id = et.creator_id
where et.contract_id is not null
