{{ config(
    materialized = 'table',
    schema = 'vitally'
) }}

with task_casted as (
    select
        *,
        parse_json(replace(traits::variant, 'None', 'null')) as traits_casted
    from {{ ref('vitally_api_tasks_active_or_archived') }}
),

task_traits as (
    select
        task_id,
        traits_casted
    from task_casted
)

select distinct f.key as key_column
from
    task_traits,
    lateral flatten(input => traits_casted) as f
