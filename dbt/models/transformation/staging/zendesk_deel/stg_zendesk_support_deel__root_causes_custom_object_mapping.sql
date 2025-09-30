-- stg_zendesk_support_deel__root_causes_custom_object_mapping

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

/*
Below are the list of attributes for Root Causes New App Object.
 */
{% set automation_rc_list =
    (
    'name',
    'option_value',
    'visible_to_profile_types',
    'root_cause_description',
    'level_2_root_cause',
    'root_cause_domain',
    'root_cause_issue_question',
    'product_teams',
    'ai_examples_root_cause',
    'ai_edge_cases_root_cause',
    'ai_description_root_cause'
    )
%}


with root_causes_object as ( -- CTE to get all JSON key/value pairs
    select
        t.id as root_cause_id,
        t.custom_object_fields as root_cause_json,
        t.created_at,
        t.updated_at,
        t.url,
        t.created_by_user_id,
        t.updated_by_user_id,
        f.key as field_name,
        f.value::string as field_value
    from {{ source('api', 'zd_support_root_cause_profile_visibility') }} as t,
        lateral flatten(
            input => parse_json(
                replace(nullif(t.custom_object_fields, 'None'), 'None', 'null')
            )
        ) as f
),

-- Extract and deduplicate visible_to_profile_types
visible_types as (
    select
        t.id as root_cause_id,
        listagg(distinct v.value::string, ',') within group (order by v.value::string) as rc_visible_to_profile_types
    from {{ source('api', 'zd_support_root_cause_profile_visibility') }} as t,
        lateral flatten(
            input => parse_json(
                replace(nullif(t.custom_object_fields, 'None'), 'None', 'null')
            ):visible_to_profile_types
        ) as v
    group by t.id
),

root_causes_mapping as ( -- CTE to group all key/value pairs by root cause
    select
        root_cause_id,
        created_at,
        updated_at,
        url,
        created_by_user_id,
        updated_by_user_id,
        root_cause_json,
        {% for field in automation_rc_list %}
            max(case when field_name = '{{ field }}' then field_value end) as {{ field }}{% if not loop.last %},{% endif %}
        {% endfor %}
    from root_causes_object
    group by all
),

final as (
    select
        -- IDs
        rcm.root_cause_id,
        rcm.created_by_user_id,
        rcm.updated_by_user_id,

        -- Strings
        rcm.option_value as root_cause_raw_name,
        rcm.root_cause_description as rc_description,
        rcm.level_2_root_cause as rc_level_2,
        rtrim(rcm.root_cause_domain, '_rc') as rc_domain,
        rcm.root_cause_issue_question as rc_issue_question,
        replace(replace(replace(replace(rcm.product_teams, '[', ''), ']', ''), '"', ''), '_product_team', '') as rc_product_team,
        rcm.ai_examples_root_cause as ai_examples_root_cause,
        rcm.ai_edge_cases_root_cause as ai_edge_cases_root_cause,
        rcm.ai_description_root_cause as ai_description_root_cause,
        rcm.url,

        -- Visible types aggregated and deduplicated
        v.rc_visible_to_profile_types,

        -- Timestamps
        rcm.created_at,
        rcm.updated_at,

        -- Semi-structured data
        rcm.root_cause_json

    from root_causes_mapping as rcm
        left join visible_types as v
            on rcm.root_cause_id = v.root_cause_id
)

select *
from final
qualify row_number() over (partition by root_cause_raw_name order by updated_at desc) = 1
