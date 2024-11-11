-- stg_zendesk_support_deel__root_causes_custom_object_mapping

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with root_causes_object as ( -- CTE to get all json pair key values
    select
        t.id as root_cause_id,
        t.external_id as root_cause_raw_name,
        t.name as root_cause_display_name,
        t.custom_object_fields as root_cause_json,
        t.created_at,
        t.updated_at,
        f.key as field_name,
        f.value::string as field_value
    from
        {{ source('api', 'zd_support_root_cause_records') }} as t,
        lateral flatten(
            input =>
            parse_json(replace(nullif(t.custom_object_fields, 'None'), 'None', 'null'))
        ) as f
),

root_causes_mapping as ( -- CTE to group all pair key values by root cause
    select
        root_cause_id,
        root_cause_raw_name,
        root_cause_display_name,
        root_cause_json,
        created_at,
        updated_at,
        max(case when field_name = 'product_team' then field_value end) as product_team,
        max(case when field_name = 'pod' then field_value end) as pod,
        max(case when field_name = 'description' then field_value end) as description,
        max(case when field_name = 'domain' then field_value end) as domain,
        max(case when field_name = 'product_vertical' then field_value end) as product_vertical
    from
        root_causes_object
    group by all
),

final as (
    select

        -- IDs
        rcm.root_cause_id,

        -- Strings
        rcm.root_cause_raw_name,
        rcm.root_cause_display_name,
        rcm.product_team,
        rcm.pod,
        rcm.description,
        rcm.domain,
        rcm.product_vertical,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        rcm.created_at,
        rcm.updated_at,

        -- Semi-structured data
        rcm.root_cause_json

    from root_causes_mapping as rcm
    where rcm.root_cause_id != '01JBHKXZAX6NWQD9KRR6AJJSKT' --filtering test_root_cause
)

select *
from final
