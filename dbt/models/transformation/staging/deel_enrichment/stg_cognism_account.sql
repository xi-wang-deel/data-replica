-- stg_cognism_account.sql

{{ config(
   materialized = 'view',
   schema = 'api',
   tags = ['hourly']
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['unique_key', 'enriched_at']) }}
            as unique_id,
        cognism_id,
        unique_key as salesforce_account_id,
        domain as account_website,
        enriched_at as account_enrichment_date,
        founded as account_year_founded,
        headcount as account_employee_count,
        hiringevent as account_hiring_event,
        hqphonenumbers as account_hq_phone_number,
        industry as account_all_industries,
        linkedinurl as account_linkedin_url,
        naics as account_naics,
        name as account_name,
        revenue as account_annual_revenue,
        shortdescription as account_short_description,
        sic as account_sic_code,
        technologies as account_tech_stack,
        type as account_ownership_type,
        location as account_location_list
    from {{ source('salesforce_enrichment','cognism_enriched_salesforce_accounts') }}

)

select *
from final
