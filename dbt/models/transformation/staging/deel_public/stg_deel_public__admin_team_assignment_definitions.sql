-- stg_deel_public__admin_team_assignment_definitions.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

{% set role_mapping = {
    'cfm': 'finance',
    'mobility': 'mobility',
    'visa': 'mobility',
    'hr': 'hrx',
    'fintech': 'fintech',
    'prm': 'payroll',
    'pim': 'payroll',
    'payroll': 'payroll',
    'legal': 'legal',
    'treasury': 'treasury',
    'support': 'customer_support',
    'regional team lead': 'hrx',
    'country owner': 'hrx',
    'country follower': 'hrx',
    'pyg': 'payroll',
    'country manager': 'payroll'
} %}

with final as (
    select
        -- IDs
        id as assignment_id,
        admin_team_id,

        -- Strings
        name as assignment_name,
        case
            {% for search_term, role_category in role_mapping.items() %}
                when contains(lower(name), '{{ search_term }}')
                    then '{{ role_category }}'
            {% endfor %}
            else 'undefined'
        end as assignment_category,

        -- Numerics
        -- Booleans
        coalesce(contains(mandatory_scopes, 'COUNTRIES'), false) as is_required_for_country_assignments,
        coalesce(contains(mandatory_scopes, 'EOR_ENTITIES'), false) as is_required_for_eor_entity_assignments,
        coalesce(contains(mandatory_scopes, 'GP_ENTITIES'), false) as is_required_for_gp_entity_assignments,
        -- Dates
        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        -- Semi-structured data
        parse_json(non_mandatory_countries) as non_mandatory_countries,
        parse_json(mandatory_countries) as mandatory_countries

    from {{ source('deel_public_stream', 'admin_team_assignment_definitions') }}
    where "_meta/op" != 'd'
)

select *
from final
