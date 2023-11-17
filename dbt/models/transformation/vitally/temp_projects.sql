{{ config(
    materialized = 'table',
    schema = 'vitally',
    unique_key = ['project_id']
) }}

{% set custom_traits = dbt_utils.get_column_values(
        table=ref('temp_projects_keys'),
        column='key_column',
) %}

with projects_casted as (
    select
        *,
        parse_json(replace(traits::variant, 'None', 'null')) as traits_casted,
        parse_json(replace(project_account::variant, 'None', 'null')) as account_parsed,
        parse_json(replace(project_status::variant, 'None', 'null')) as project_status_parsed,
        parse_json(replace(project_category::variant, 'None', 'null')) as project_category_parsed
    from {{ ref('vitally_api_projects_active_or_archived') }}
    where archived_at is null
),

projects_parsed as (
    select
        account_parsed['externalId']::int as organization_id,
        project_status_parsed['name']::varchar as project_status_name,
        trim(regexp_replace(project_category_parsed['name']::varchar, '[^[:ascii:]]')) as project_category_name, -- remove emojis from the project name
        * exclude (organization_id)
    from projects_casted
),

flattened as (
    select
        p.project_id,
        f.key,
        nullif(trim(f.value), 'null') as value
    from
        projects_casted as p,
        lateral flatten(input => traits_casted) as f
),

looped as (
    select *
    from
        flattened
        pivot (
            max(value) for key in (

            {% for trait in custom_traits %} --noqa: LT02
                    '{{ trait }}'
                {% if not loop.last %}, {% endif %} --noqa: LT02
                {% endfor %}
            )

        ) as p (
            emp_id_renamed,

            {% for trait in custom_traits %} --noqa: LT02
                "{{ trait }}"
                {% if not loop.last %}, {% endif %} --noqa: LT02
            {% endfor %}

        )
    order by emp_id_renamed
),

final as (
    select
        a.email as project_owner_email,
        nc.* exclude (traits_casted),
        l.* exclude (emp_id_renamed)
    from projects_parsed as nc
        left join looped as l
            on nc.project_id = l.emp_id_renamed
        left join {{ ref('stg_vitally_deel__admins') }} as a
            on nc.owned_by_vitally_user_id = a.user_id
)

select *
from final
