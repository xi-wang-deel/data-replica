----int_account_enrichment_country_clean_up.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

with dim_country as (

    select
        *,
        case
            when name = 'United States' then name
            when name = 'Czechia' then official_name else webflow_name
        end as zi_country_match,

        case
            when name = 'United States' then name
            when name = 'Czechia' then official_name
            when webflow_name = 'South Korea' then 'Republic of Korea'
            when webflow_name = 'Vietnam' then name
            when webflow_name = 'Russia' then name
            else webflow_name
        end as cg_country_match

    from {{ ref('stg_seeds_countries') }}
),

country_clean_up as (

    select
        sfdc.account_id,
        sfdc.account_billing_country_name as sfdc_country,
        rc.alpha_2 as revops_country_iso_2,
        zic.alpha_2 as zoominfo_iso_2,
        sfdc.account_country_iso_code as sfdc_country_iso_2,
        case when w.sfdc_zoominfo_domain_match then zic.alpha_2 end as zoominfo_country_iso_2, --1500 accounts not mapped to a country
        case when w.sfdc_duns_and_bradstreet_domain_match then dbc.alpha_2 end as duns_and_bradstreet_country_iso_2, --2500 accounts not mapped to a country
        case when w.sfdc_crunchbase_domain_match then cbc.alpha_2 end as crunchbase_country_iso_2, --1200 accounts not mapped to a country
        cgc.alpha_2 as cognism_country_iso_2, --2500 accounts not mapped to a country

        coalesce(
            zoominfo_country_iso_2,
            duns_and_bradstreet_country_iso_2,
            cognism_country_iso_2,
            crunchbase_country_iso_2,
            revops_country_iso_2,
            sfdc_country_iso_2
        ) as country_iso_2_enriched,
        tpc.sub_region as sub_region_enriched,
        tpc.deel_region as region_enriched

    from {{ ref('stg_salesforce_deel__accounts') }} as sfdc
        left join {{ ref('int_account_enrichment_website_clean_up') }} as w
            on sfdc.account_id = w.account_id

        left join dim_country as rc
            on sfdc.revops_country = rc.name

        left join dim_country as zic
            on lower(sfdc.zoominfo_country) = lower(zic.zi_country_match)

        left join dim_country as dbc
            on sfdc.duns_and_bradstreet_country = dbc.name

        left join dim_country as cbc
            on replace(sfdc.crunchbase_country, 'The Netherlands', 'Netherlands') = cbc.zi_country_match

        left join dim_country as cgc
            on sfdc.cognism_country = cgc.cg_country_match

        left join dim_country as tpc
            on country_iso_2_enriched = tpc.alpha_2

)

select * from country_clean_up
