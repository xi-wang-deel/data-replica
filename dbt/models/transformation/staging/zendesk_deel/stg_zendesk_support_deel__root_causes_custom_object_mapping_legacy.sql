-- stg_zendesk_support_deel__root_causes_custom_object_mapping_legacy

{{ config(
    materialized = 'table',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

/*
Below are the list of attributes for Root Causes.
 */
{% set automation_rc_list =
    (
    'product_team',
    'pod',
    'description',
    'domain',
    'product_vertical',
    'contract_type',
    'product_feature_list',
    'relevant_ops_team')
%}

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
    qualify row_number() over (partition by t.id, field_name order by t._audit_created_date desc) = 1
),

root_causes_mapping as ( -- CTE to group all pair key values by root cause
    select
        root_cause_id,
        root_cause_raw_name,
        root_cause_display_name,
        root_cause_json,
        created_at,
        updated_at,
    {% for field in automation_rc_list %}
        max(case when field_name = '{{ field }}' then field_value end) as {{ field }}{% if not loop.last %},{% endif %}
    {% endfor %}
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
        rcm.contract_type,
        rcm.product_feature_list,
        rcm.relevant_ops_team,
        regexp_replace(
            regexp_replace(
                regexp_replace(
                    regexp_replace(
                        rcm.product_team,
                        '^product_team_', '' -- Remove 'product_team_' at the start
                    ),
                    '_product_team$', '' -- Remove '_product_team' at the end
                ),
                '___', ' & ' -- Replace '___' with ' & '
            ),
            '_', ' ' -- Replace single underscores with spaces
        ) as formatted_product_team,
        regexp_replace(
            regexp_replace(
                regexp_replace(
                    regexp_replace(
                        rcm.domain,
                        '^domain_', '' -- Remove 'domain_' at the start
                    ),
                    '_domain', '' -- Remove '_domain' at the end
                ),
                '___', ' & ' -- Replace '___' with ' & '
            ),
            '_', ' ' -- Replace single underscores with spaces
        ) as formatted_domain,
        regexp_replace(
            regexp_replace(
                regexp_replace(
                    regexp_replace(
                        regexp_replace(
                            rcm.product_vertical,
                            '^product_vertical_', '' -- Remove 'domain_' at the start
                        ),
                        '__', ': '
                    ),
                    '_product_vertical', '' -- Remove '_domain' at the end
                ),
                '___', ' & ' -- Replace '___' with ' & '
            ),
            '_', ' ' -- Replace single underscores with spaces
        ) as formatted_product_vertical,
        case
            when formatted_product_vertical = 'deel hr'
                then 'Deel HR'
            when formatted_product_vertical = 'deel it'
                then 'Deel IT'
            when formatted_product_vertical = 'eor'
                then 'EOR'
            when formatted_product_vertical = 'payroll: us'
                then 'Payroll: US'
            else initcap(formatted_product_vertical)
        end as product_vertical_label, -- reformat the product vertical label to be more readable and align with standards. We don't have this field in the 'field options' table so have to do it manually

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
