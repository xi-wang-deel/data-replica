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
    'option_value',
    'root_cause_description',
    'visible_to_profile_types')
%}


with root_causes_object as ( -- CTE to get all JSON key/value pairs
    select
        t.id as root_cause_id,
        t.custom_object_fields as root_cause_json,
        t.created_at,
        t.updated_at,
        f.key as field_name,
        f.value::string as field_value
    from {{ source('api', 'zd_support_root_cause_profile_visibility') }} as t,
         lateral flatten(
            input => parse_json(
                replace(nullif(t.custom_object_fields, 'None'), 'None', 'null')
            )
         ) as f
    qualify row_number() over (partition by t.id, field_name order by t._audit_created_date desc) = 1
),

-- Extract and deduplicate visible_to_profile_types
visible_types as (
    select distinct
        t.id as root_cause_id,
        v.value::string as visible_type
    from {{ source('api', 'zd_support_root_cause_profile_visibility') }} as t,
         lateral flatten(
            input => parse_json(
                replace(nullif(t.custom_object_fields, 'None'), 'None', 'null')
            ):visible_to_profile_types
         ) v
),

root_causes_mapping as ( -- CTE to group all key/value pairs by root cause
    select
        root_cause_id,
        root_cause_json,
        created_at,
        updated_at,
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

        -- Strings
        rcm.option_value as root_cause_raw_name,
        rcm.root_cause_description as rc_description,

        -- Visible types aggregated and deduplicated
        listagg(v.visible_type, ',') within group (order by v.visible_type) as rc_visible_to_profile_types,

        -- Timestamps
        rcm.created_at,
        rcm.updated_at,

        -- Semi-structured data
        rcm.root_cause_json

    from root_causes_mapping as rcm
    left join visible_types v
        on rcm.root_cause_id = v.root_cause_id
    group by
        rcm.root_cause_id,
        rcm.option_value,
        rcm.root_cause_description,
        rcm.created_at,
        rcm.updated_at,
        rcm.root_cause_json
)

select *
from final