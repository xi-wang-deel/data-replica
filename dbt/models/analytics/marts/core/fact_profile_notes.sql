{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "core",
    tags = ["admin", "hourly", "transform"]
) }}

select
    p.profile_note_id as id,
    p.profile_id,
    p.created_at created_at,
    k.value['reporterId']::varchar as reporter_id,
    (k.value['timestamp']::varchar)::timestamp as modified_at,
    k.value['text']::varchar as note_text,
    iff(check_json(k.value['text']::varchar) is null, parse_json(k.value['text']::varchar), null)['reason']::varchar as ex_reason,
    iff(check_json(k.value['text']::varchar) is null, parse_json(k.value['text']::varchar), null)['tag']::varchar as ex_tag,
    try_cast(iff(check_json(k.value['text']::varchar) is null, parse_json(k.value['text']::varchar), null)['required_action_date']::text as date) as ex_required_action_date,
    rank() over(partition by profile_id, ex_tag order by modified_at desc) as ex_rank
from
    {{ ref('stg_deel_admin__profile_notes') }} as p,
    lateral flatten(p.profile_note_values) k
where k.value['timestamp']::varchar != '${NOW()}'
qualify modified_at = max(modified_at) over(partition by p.profile_note_id)
