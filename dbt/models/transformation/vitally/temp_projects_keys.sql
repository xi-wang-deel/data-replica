{{ config(
    materialized = 'table',
    schema = 'vitally'
) }}

with projects_casted as (
    select
        *,
        parse_json(replace(traits::variant, 'None', 'null')) as traits_casted
    from {{ ref('vitally_api_projects_active_or_archived') }}
),

projects_traits as (
    select
        project_id,
        traits_casted
    from projects_casted
)

select distinct f.key as key_column
from
    projects_traits,
    lateral flatten(input => traits_casted) as f
