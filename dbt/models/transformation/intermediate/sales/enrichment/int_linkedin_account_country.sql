--int_linkedin_account_country.sql
{{ config(
   materialized = 'table',
   schema = 'sales',
   tags = ['salesforce']
 )
}}

with linkedin_account as (

    select *
    from {{ ref('stg_linkedin_scraper_account') }}

),

linkedin_headcount as (
    select
        ap.profile_property_id,
        a.linkedin_url,
        ap.linkedin_page_name,
        ap.json_data,
        ap.created_at as last_enrichment_date,
        a.salesforce_object_id as account_id
    from {{ ref('stg_linkedin_scraper_accounts_properties') }} as ap
        inner join linkedin_account as a
            on ap.profile_id = a.profile_id
    where ap.linkedin_page_name = 'headcount'
    qualify 1 = row_number() over (partition by ap.profile_id, ap.linkedin_page_name order by ap.created_at desc) --only get the latest information
),

final as (
    select
        lh.account_id,
        lh.linkedin_url,
        lh.last_enrichment_date,
        --aggregation to remove the cases where the city and the country have the same name
        max(try_cast(replace(j.value:count::string, ',', '') as int)) as employee_count,
        j.value:location::string as employee_location
    from linkedin_headcount as lh,
        lateral flatten(input => lh.json_data) as j
    group by all
)

select
    {{ dbt_utils.generate_surrogate_key(['account_id', 'employee_location']) }} as unique_key,
    *
from final
