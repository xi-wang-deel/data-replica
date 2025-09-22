--int_account_enriched_firmographics.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

{% set tp_sources = ['linkedin','zoominfo', 'cognism', 'duns_and_bradstreet','crunchbase','revops'] %}

with account_region as (
    select
        account_id,
        region_enriched
    from {{ ref('int_account_enriched_country') }}
),

zoominfo_under_management as (
    select *
    from {{ ref('int_zoominfo_account') }}
),

cognism_under_management as (
    select *
    from {{ ref('base_cognism_account') }}
),

zoominfo_historical as (
    select
        "ZoomInfo Company ID" as zoominfo_company_id,
        min("Latest Exported Date") as zoominfo_first_enrichment_date,
        min(case when "Company Country" is not null then "Latest Exported Date" end) as zoominfo_first_enrichment_country_date,
        min(case when "Employees" is not null then "Latest Exported Date" end) as zoominfo_first_enrichment_employees_date
    from {{ ref('zoominfo_companies_under_management') }}
    group by 1
),

cognism_historical as (
    select
        salesforce_account_id,
        min(account_enrichment_date) as cognism_first_enrichment_date,
        min(case when account_employee_count is not null then account_enrichment_date end) as cognism_first_enrichment_employee_date
    from {{ ref('stg_cognism_account') }}
    group by 1
),

number_of_locations as (
    select
        account_id,
        count(distinct country_name) as number_of_countries
    from {{ ref('stg_salesforce_deel__account_country_insights') }}
    group by 1
),

linkedin as (
    select
        account_id,
        industry as linkedin_industry,
        year_founded,
        job_openings_count
    from {{ ref('int_linkedin_account') }}
),

linkedin_historical as (
    select
        l.salesforce_object_id,
        max(lp.created_at::date) as linkedin_last_enrichment_date,
        min(lp.created_at::timestamp) as linkedin_first_enrichment_date,
        min(case when lp.associated_members is not null then lp.created_at::timestamp end) as linkedin_first_enrichment_employee_date,
        min(case when lp.headquarters is not null then lp.created_at::timestamp end) as linkedin_first_enrichment_hq_date
    from {{ ref('stg_linkedin_scraper_accounts_properties') }} as lp
        left join {{ ref('stg_linkedin_scraper_account') }} as l
            on lp.profile_id = l.profile_id
    group by 1
),

industry_mapping as (
    select
        enrichment_industry,
        replace(third_party_industry, ';', ',') as third_party_industry
    from {{ ref('enrichment_industry_mapping') }}
),

--todo add WINN.AI data points
final as (
    select
        a.account_id,
        a.zoominfo_id,
        ar.region_enriched,
        --industry
        replace(
            coalesce(
                l.linkedin_industry,
                zi.zoominfo_industry,
                cog.account_all_industries[0]::string,
                a.cognism_industry,
                a.crunchbase_industry,
                a.duns_and_bradstreet_industry,
                a.revops_industry
            ), '&', 'and')
            as industry_enriched_unmapped,

        coalesce(im.enrichment_industry, 'Other') as industry_enriched,
        concat(
            {% for tp_source in tp_sources %}
                case when {{ tp_source }}_industry is null then '' else concat('{{ tp_source }}: ', {{ tp_source }}_industry, '; ') end
                {% if not loop.last %}, {% endif %}
            {% endfor %}
        ) as industry_enriched_sources_list,

        --funding
        coalesce(a.pitchbook_total_funding_amount, zi.zoominfo_total_funding_amount) as total_funding_amount_enriched,
        coalesce(a.pitchbook_latest_funding_amount, zi.zoominfo_latest_funding_amount) as latest_funding_amount_enriched,
        coalesce(a.pitchbook_latest_funding_date, zi.zoominfo_latest_funding_date) as latest_funding_date_enriched,
        coalesce(a.pitchbook_latest_funding_round, zi.zoominfo_recent_funding_round) as latest_funding_round_enriched,

        --year founded
        coalesce(l.year_founded, cog.account_year_founded, zi.zoominfo_founded_year) as year_founded_enriched,

        --revenue
        coalesce(cog.account_annual_revenue, zi.zoominfo_company_annual_revenue, a.annual_revenue) as annual_revenue_enriched,

        --ownership
        coalesce(cog.account_ownership_type, zi.zoominfo_ownership_type) as ownership_type_enriched,

        --job_posts
        l.job_openings_count as job_openings_enriched,

        --employee growth
        --todo add data from snapshots
        zi.zoominfo_1_year_employee_growth as employee_growth_1_year_enriched,
        zi.zoominfo_2_year_employee_growth as employee_growth_2_year_enriched,

        --locations
        greatest_ignore_nulls(zi.zoominfo_number_of_location, nl.number_of_countries) as number_of_locations_enriched,

        --budget
        zi.zoominfo_marketing_budget as marketing_budget_enriched,
        zi.zoominfo_finance_budget as finance_budget_enriched,
        zi.zoominfo_it_budget as it_budget_enriched,
        zi.zoominfo_hr_budget as hr_budget_enriched,

        --enrichment dates
        greatest_ignore_nulls(zi.zoominfo_latest_exported_at, cog.account_enrichment_date, lh.linkedin_last_enrichment_date)
            as last_enrichment_date,
        least_ignore_nulls(zh.zoominfo_first_enrichment_date, ch.cognism_first_enrichment_date, lh.linkedin_first_enrichment_date)
            as first_enrichment_date,
        --only Zoominfo has an APi that we can capture the first date of the country
        least_ignore_nulls(zh.zoominfo_first_enrichment_country_date, lh.linkedin_first_enrichment_hq_date) as first_enrichment_country_date,
        least_ignore_nulls(
            zh.zoominfo_first_enrichment_employees_date, ch.cognism_first_enrichment_employee_date, lh.linkedin_first_enrichment_employee_date
        ) as first_enrichment_employee_date,

        --enrichment dates per tool
        --linkedin
        lh.linkedin_last_enrichment_date,
        lh.linkedin_first_enrichment_date,
        lh.linkedin_first_enrichment_hq_date,
        lh.linkedin_first_enrichment_employee_date,

        --zoominfo
        zi.zoominfo_latest_exported_at as zoominfo_last_enrichment_date,
        zh.zoominfo_first_enrichment_date,
        zh.zoominfo_first_enrichment_country_date,
        zh.zoominfo_first_enrichment_employees_date,

        --cognism (no enrichment for HQ)
        cog.account_enrichment_date as cognism_last_enrichment_date,
        ch.cognism_first_enrichment_date,
        ch.cognism_first_enrichment_employee_date

    from {{ ref('stg_salesforce_deel__accounts') }} as a
        left join account_region as ar
            on a.account_id = ar.account_id
        left join zoominfo_under_management as zi
            on a.account_id = zi.account_id
        left join linkedin as l
            on a.account_id = l.account_id
        left join cognism_under_management as cog
            on a.account_id = cog.salesforce_account_id
        left join industry_mapping as im
            on lower(im.third_party_industry) = lower(industry_enriched_unmapped)
        left join zoominfo_historical as zh
            on a.zoominfo_id = zh.zoominfo_company_id
        left join cognism_historical as ch
            on a.account_id = ch.salesforce_account_id
        left join linkedin_historical as lh
            on a.account_id = lh.salesforce_object_id
        left join number_of_locations as nl
            on a.account_id = nl.account_id

)

select * from final
