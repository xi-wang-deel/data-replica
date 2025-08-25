-- int_zendesk_support_deel__root_cause_mapping.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with root_causes_custom_mappings as ( -- Owner: @steven.underwood | Source: Zendesk object that stores the RC–Domain–Vertical mapping spreadsheet maintained by the Apps & Automations team.
    select *
    from {{ ref('stg_zendesk_support_deel__root_causes_custom_object_mapping_legacy') }}
),

field_option_labels as ( --CTE to be able to join product_team & domain to  root_causes_custom_mappings object
    select
        fo.value as raw_value,
        fo.name as label_value
    from {{ ref('stg_zendesk_support_deel__tickets_field_option') }} as fo
    where
        fo.value like '%_product_team'
        or fo.value like '%_domain'
),

business_unit_zendesk_mapping as (
    select *
    from {{ ref('business_unit_zendesk_mapping') }}
),

final as ( -- merging custom object with labels to map domains & product teams
    select
        rc.root_cause_raw_name,
        rc.root_cause_display_name,
        domain.label_value as domain_label,
        product_team.label_value as product_team_label,
        rc.product_vertical_label,
        buzm.business_unit,
        buzm.primary_product_code

    from
        root_causes_custom_mappings as rc
        left join field_option_labels as domain
            on rc.formatted_domain = lower(domain.label_value)
        left join field_option_labels as product_team
            on rc.formatted_product_team = lower(product_team.label_value)
        left join business_unit_zendesk_mapping as buzm
            on product_team.raw_value = buzm.custom_product_team
    qualify row_number() over (
        partition by rc.root_cause_raw_name, rc.root_cause_display_name
        order by
            case
                when buzm.business_unit is not null and buzm.primary_product_code is not null then 1
                when buzm.business_unit is not null then 2
                else 3
            end
    ) = 1 -- given dups prioritize rows with business_unit and primary_product_code filled
)

select *
from
    final
