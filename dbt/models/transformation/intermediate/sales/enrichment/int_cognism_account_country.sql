--int_cognism_account_country.sql
{{ config(
   materialized = 'table',
   schema = 'sales',
   tags = ['hourly']
 )
}}

with final as (

    select
        ca.salesforce_account_id,
        c.value:country::string as country,
        ca.account_enrichment_date
    from {{ ref('stg_cognism_account') }} as ca,
        lateral flatten(input => ca.account_location_list) as c
    group by all
)

select
    {{ dbt_utils.generate_surrogate_key(['salesforce_account_id', 'country']) }} as unique_key,
    *
from final
