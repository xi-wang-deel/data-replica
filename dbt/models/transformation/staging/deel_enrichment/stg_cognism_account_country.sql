-- stg_cognism_account_country.sql

{{ config(
   materialized = 'view',
   schema = 'api',
   tags = ['salesforce']
) }}

with final as (
    select
        unique_key as salesforce_account_id,
        search_criteria:account:ids::array[0]::varchar as cognism_account_id,
        search_criteria:countries::array[0]::varchar as country_name,
        result_count as total_employees_in_country,
        enriched_at
    from {{ source('salesforce_enrichment','cognism_searching_results') }}
    where enrichment_type = 'SEARCH_EMPLOYEES_BY_COUNTRY'

)

select
    {{ dbt_utils.generate_surrogate_key(['salesforce_account_id', 'country_name']) }} as unique_id,
    *
from final
