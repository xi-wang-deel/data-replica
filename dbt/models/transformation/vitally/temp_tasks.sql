{{ config(
    materialized = 'table',
    schema = 'vitally',
    unique_key = ['task_id']
) }}

{% set custom_traits = dbt_utils.get_column_values(
        table=ref('temp_tasks_keys'),
        column='key_column',
) %}

with tasks_casted as (
    select
        *,
        trim(replace(get_path(projects, '[0]:id'), '"')) as project_id,
        parse_json(replace(traits::variant, 'None', 'null')) as traits_casted
    from {{ ref('vitally_api_tasks_active_or_archived') }}
    where archived_at is null

),

flattened as (
    select
        t.task_id,
        f.key,
        nullif(trim(f.value), 'null') as value
    from
        tasks_casted as t,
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
        ac.organization_id,
        a.email as assignee_email,
        c.name as category_name,
        nc.* exclude (traits_casted, organization_id),
        l.* exclude (emp_id_renamed)
    from tasks_casted as nc
        left join looped as l
            on nc.task_id = l.emp_id_renamed
        left join {{ ref('stg_vitally_deel__accounts') }} as ac
            on nc.account_id = ac.account_id
        left join {{ ref('stg_vitally_deel__category') }} as c
            on nc.category_id = c.category_id
        left join {{ ref('stg_vitally_deel__admins') }} as a
            on nc.assigned_to = a.user_id
)

select *
from final
