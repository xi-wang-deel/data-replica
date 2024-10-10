-- stg_deel_public__admin_team_assignments_definitions.sql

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
        is_required,
        -- Dates
        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data

    from {{ source('deel_public', 'admin_team_assignment_definitions') }}
    where _fivetran_deleted = false
)

select *
from final
