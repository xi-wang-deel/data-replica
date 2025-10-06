-- stg_zoominfo_deel__accounts


{{ config(
   materialized = 'table',
   schema = 'zoominfo_deel',
   tags = ['salesforce']
) }}


with final as (
    select
        --ids
        "ZoomInfo Company ID" as zoominfo_company_id,
        "Company ID (Ultimate Parent)" as zoominfo_ultimate_parent_company_id,
        "Company ID (Immediate Parent)" as zoominfo_immediate_parent_company_id,


        --urls
        "Website" as zoominfo_api_website,
        "LinkedIn Company Profile URL" as zoominfo_linkedin_url,


        --strings
        "Company Name" as zoominfo_company_name,
        "Ownership Type" as zoominfo_ownership_type,
        "Business Model" as zoominfo_business_model,
        "Company Street Address" as zoominfo_company_street,
        "Company City" as zoominfo_company_city,
        "Company Country" as zoominfo_company_country,
        "Company State" as zoominfo_company_state,
        "Company Zip Code" as zoominfo_company_zip_code,
        "Company Is Acquired" as is_acquired,


        --industry
        "SIC Code 1" as zoominfo_sic_code,
        "NAICS Code 1" as zoominfo_naics_code,
        "Primary Industry" as zoominfo_industry,
        "Primary Sub-Industry" as zoominfo_sub_industry,
        "All Industries" as zoominfo_all_industries,
        "All Sub-Industries" as zoominfo_all_sub_industries,
        "Industry Hierarchical Category" as zoominfo_main_industry,
        "Secondary Industry Hierarchical Category" as zoominfo_main_sub_industry,
        "Recent Funding Round" as zoominfo_recent_funding_round,
        "Recent Investors" as zoominfo_recent_investors,
        "All Investors" as zoominfo_all_investors,
        "Certified Active Company" as is_certified_active_company,
        "Relationship (Immediate Parent)" as zoominfo_relationship_to_parent,


        --numeric
        "Founded Year" as zoominfo_founded_year,
        "Revenue (in 000s)" * 1000 as zoominfo_company_annual_revenue,
        "Est. Marketing Department Budget (in 000s)" * 1000 as zoominfo_marketing_budget,
        "Est. Finance Department Budget (in 000s)" * 1000 as zoominfo_finance_budget,
        "Est. IT Department Budget (in 000s)" * 1000 as zoominfo_it_budget,
        "Est. HR Department Budget (in 000s)" * 1000 as zoominfo_hr_budget,
        "Employees" as zoominfo_employee_number,
        "Past 1 Year Employee Growth Rate" as zoominfo_1_year_employee_growth,
        "Past 2 Year Employee Growth Rate" as zoominfo_2_year_employee_growth,
        "Total Funding Amount (in 000s)" * 1000 as zoominfo_total_funding_amount,
        "Recent Funding Amount (in 000s)" * 1000 as zoominfo_latest_funding_amount,
        "Number of Locations" as zoominfo_number_of_location,


        --Timestamps


        "Latest Exported Date" as zoominfo_latest_exported_at,
        TO_CHAR(TO_DATE("Recent Funding Date", 'DD-MON-YY'), 'YYYY-MM-DD') as zoominfo_latest_funding_date,
        TO_CHAR(TO_DATE("Certification Date", 'MON DD, YYYY'), 'YYYY-MM-DD') as zoominfo_certification_date


    from {{ ref('zoominfo_companies_under_management') }}
    where dbt_valid_to is null
)


select * from final
