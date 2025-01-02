-- int_marketing_programs

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
) }}

select
    {{ dbt_utils.generate_surrogate_key(
        ['utm_medium', 'is_searchbrand_type', 'is_abm_campaign']
    ) }} as unique_key,
    *
from {{ ref('marketing_programs_mapping') }}
