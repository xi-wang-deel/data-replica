----int_account_enriched_country.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
  )
}}

/*
Logic to get the most accurate country from the external sources.
Most third party tools default to US when they dont have enough details.
The goal with this logic is to avoid the inflation of accounts in US.
For that reason we prioritize the third party tools that have information that the account is outside of NAM.
or this reason we use the prioritization APAC > EMEA > LATAM > NAM

Within each region, there are better third party sources than others, which is also reflected in the dictionary below.
This logic comes from RevOps knowledge in territory carving and can be adjust every year.
*/

{% set region_source_order = {
       'APAC': ['override','cognism', 'duns_and_bradstreet','zoominfo','crunchbase','revops','sfdc'],
       'EMEA': ['override','duns_and_bradstreet','cognism','zoominfo','crunchbase','revops','sfdc'],
       'LATAM': ['override','duns_and_bradstreet','zoominfo','cognism','crunchbase','revops','sfdc'],
       'NAM': ['override','duns_and_bradstreet','zoominfo','cognism','crunchbase','revops','sfdc']
} %}
{% set tp_sources = ['zoominfo', 'cognism', 'duns_and_bradstreet','crunchbase','revops','sfdc'] %}

with override_country as (
    select
        override_account_id,
        override_type,
        max_by(override_new_value, override_created_at) as override_country
    from {{ ref('stg_salesforce_deel__enrichment_override') }}
    where override_type in ('Country')
    group by all
),

dim_country as (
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

zoominfo_under_management as (
    select
        account_id,
        zoominfo_company_country
    from {{ ref('int_zoominfo_account') }}
),

--todo add cognism HQ

country_clean_up as (
    select
        sfdc.account_id,
        replace(sfdc.crunchbase_country, 'The Netherlands', 'Netherlands') as crunchbase_country_clean,

        --country
        sfdc.account_billing_country_name as sfdc_country,
        rc.alpha_2 as revops_country_iso_2,
        sfdc.account_country_iso_code as sfdc_country_iso_2,
        case when w.sfdc_zoominfo_domain_match then coalesce(zic_2.alpha_2, zic.alpha_2) end as zoominfo_country_iso_2,            --1500 accounts not mapped to a country
        case when w.sfdc_duns_and_bradstreet_domain_match then dbc.alpha_2 end as duns_and_bradstreet_country_iso_2, --2500 accounts not mapped to a country
        case when w.sfdc_crunchbase_domain_match then cbc.alpha_2 end as crunchbase_country_iso_2,          --1200 accounts not mapped to a country
        cgc.alpha_2 as cognism_country_iso_2,   --2500 accounts not mapped to a country
        poc.alpha_2 as override_country_iso_2,

        --region
        rc.deel_region as revops_region,
        sfc.deel_region as sfdc_region,
        case when w.sfdc_zoominfo_domain_match then zic.deel_region end as zoominfo_region,                   --1500 accounts not mapped to a country
        case
            when w.sfdc_duns_and_bradstreet_domain_match
                then dbc.deel_region
        end as duns_and_bradstreet_region,        --2500 accounts not mapped to a country
        case when w.sfdc_crunchbase_domain_match then cbc.deel_region end as crunchbase_region,                 --1200 accounts not mapped to a country
        cgc.deel_region as cognism_region,                    --2500 accounts not mapped to a country
        poc.deel_region as override_region
    from {{ ref('stg_salesforce_deel__accounts') }} as sfdc
        left join {{ ref('int_account_enriched_website') }} as w
            on sfdc.account_id = w.account_id

        left join zoominfo_under_management as zi
            on sfdc.account_id = zi.account_id

        left join dim_country as rc
            on sfdc.revops_country = rc.name

        left join dim_country as zic
            on lower(sfdc.zoominfo_country) = lower(zic.zi_country_match)

        left join dim_country as dbc
            on sfdc.duns_and_bradstreet_country = dbc.name

        left join dim_country as cbc
            on crunchbase_country_clean = cbc.zi_country_match

        left join dim_country as cgc
            on sfdc.cognism_country = cgc.cg_country_match

        left join dim_country as sfc
            on sfdc.account_country_iso_code = sfc.alpha_2

        left join dim_country as zic_2
            on lower(zi.zoominfo_company_country) = lower(zic_2.zi_country_match)

        left join override_country as po
            on sfdc.account_id = po.override_account_id

        left join dim_country as poc
            on po.override_country = poc.name
),

region_selector as (
    select
        cc.account_id,
        case
            when cc.override_country_iso_2 is not null then cc.override_country_iso_2
            {% for region, sources in region_source_order.items() %}
                {% for source in sources %}
                    when {{ source }}_region = '{{ region }}' then {{ source }}_country_iso_2
                {% endfor %}
            {% endfor %}
        end
            as hq_country_iso_2_enriched,

        case
            {% for tp_source in tp_sources %}
                when {{ tp_source }}_country_iso_2 = hq_country_iso_2_enriched
                    then '{{ tp_source }}'
            {% endfor %}
        end
            as hq_country_iso_2_enriched_source,

        concat(
            {% for tp_source in tp_sources %}
                case when {{ tp_source }}_country_iso_2 is null then '' else concat('{{ tp_source }}: ', {{ tp_source }}_country_iso_2, '; ') end
                {% if not loop.last %}, {% endif %}
            {% endfor %}
        ) as hq_country_iso_2_enriched_sources_list,

        tpc.name as hq_country_name_enriched,
        tpc.sub_region as sub_region_enriched,
        tpc.deel_region as region_enriched

    from country_clean_up as cc
        left join dim_country as tpc
            on hq_country_iso_2_enriched = tpc.alpha_2
)

select * from region_selector
