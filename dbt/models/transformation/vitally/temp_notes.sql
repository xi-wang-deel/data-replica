{{ config(
    materialized = 'table',
    schema = 'vitally',
    unique_key = ['note_id']
) }}

{% set custom_traits = dbt_utils.get_column_values(
        table=ref('temp_notes_keys'),
        column='key_column',
) %}

with notes_casted as (
    select
        *,
        parse_json(replace(traits::variant, 'None', 'null')) as traits_casted
    from {{ ref('vitally_api_notes_active_or_archived') }}
    where archived_at is null
),

flattened as (
    select
        n.note_id,
        f.key,
        nullif(trim(f.value), 'null') as value
    from
        notes_casted as n,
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
        a.email as author_email,
        c.name as category_name,
        nc.* exclude (traits_casted, organization_id),
        l.* exclude (emp_id_renamed)
    from notes_casted as nc
        left join looped as l
            on nc.note_id = l.emp_id_renamed
        left join {{ ref('stg_vitally_deel__accounts') }} as ac
            on nc.accountid = ac.account_id
        left join {{ ref('stg_vitally_deel__category') }} as c
            on nc.category_id = c.category_id
        left join {{ ref('stg_vitally_deel__admins') }} as a
            on nc.author_id = a.user_id

)

select *
from final
