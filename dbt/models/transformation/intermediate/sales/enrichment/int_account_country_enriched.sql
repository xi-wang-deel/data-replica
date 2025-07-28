--int_account_country_enriched.sql
{{ config(
   materialized = 'table',
   schema = 'sales',
   tags = ['salesforce']
 )
}}

{% set primary_product_codes = ['ic','gp','eor','peo','usp','cor'] %}

with countries as (
    select *
    from {{ ref('stg_seeds_countries') }}
),

accounts as (
    select
        sf_account_id,
        organization_id
    from {{ ref('stg_deel_public__salesforce_accounts') }}
),

cognism_employee_per_country as (
    select
        salesforce_account_id,
        country_name,
        total_employees_in_country
    from {{ ref('stg_cognism_account_country') }}
    qualify 1 = row_number() over (partition by salesforce_account_id, country_name order by enriched_at desc) --get the latest enrichment per country only

),

cognism_countries as (
    select
        sa.organization_id,
        ca.*,
        c.alpha_2 as country_iso_2,
        total_employees_in_country
    from {{ ref('int_cognism_account_country') }} as ca
        left join accounts as sa
            on ca.salesforce_account_id = sa.sf_account_id
        left join countries as c
            on ca.country = c.name
        left join cognism_employee_per_country ce
            on ca.salesforce_account_id = ce.salesforce_account_id
            and ca.country = ce.country_name
),

linkedin_countries as (
    select
        sa.organization_id,
        l.account_id,
        c.alpha_2 as country_iso_2,
        max(l.employee_count) as employee_count,
        last_enrichment_date
    from {{ ref('int_linkedin_account_country') }} as l
        left join countries as c
            on l.employee_location like concat('%', c.name, '%')
        left join accounts as sa
            on l.account_id = sa.sf_account_id
    group by all
),

contracts_countries as (
    select
        dc.organization_id,
        dc.account_id,
        coalesce(dc.contract_country, 'no_country_assigned') as country_iso_2,
        listagg(
            distinct case when dc.primary_product_code = 'no_primary_product_attributed' then 'other' else dc.primary_product_code end, ','
        ) within group (order by case when dc.primary_product_code = 'no_primary_product_attributed' then 'other' else dc.primary_product_code end asc)
            as contract_product_list,

        --get number of contracts for each primary product
        {% for primary_product_code in primary_product_codes %}
            count(distinct case when dc.primary_product_code = '{{ primary_product_code }}' then dc.contract_id end)
                as {{ primary_product_code }}_contracts,
        {% endfor %}
        count(distinct dc.contract_id) as total_contract_count,
        max(created_at) as last_contract_created_at
    from {{ ref('int_contracts') }} as dc
    where dc.is_active_now
    group by all
),

revenue_countries as (
    select
        fr.organization_id,
        sa.sf_account_id as account_id,
        coalesce(dc.contract_country, 'no_country_assigned') as country_iso_2,
        array_agg(distinct case when fr.revenue_in_usd > 0 then dc.primary_product_code end) as revenue_product_list,

        --get revenue for each primary product
        {% for primary_product_code in primary_product_codes %}
            sum(case when dc.primary_product_code = '{{ primary_product_code }}' then fr.revenue_in_usd end)
                as {{ primary_product_code }}_revenue,
        {% endfor %}
        sum(fr.revenue_in_usd) as revenue_in_usd,
        max(revenue_date) as last_revenue_date
    from {{ ref('fact_revenues_base') }} as fr
        left join {{ ref('int_contracts') }} as dc
            on fr.contract_id = dc.contract_id
        left join accounts as sa
            on fr.organization_id = sa.organization_id
    where date_trunc(month, fr.revenue_date) >= date_trunc(month, current_date) - interval '2 month'
    group by all
),

spine as (

    (select
        salesforce_account_id as account_id,
        organization_id,
        country_iso_2
    from cognism_countries)
    union distinct
    (select
        account_id,
        organization_id,
        country_iso_2
    from linkedin_countries)
    union distinct
    (select
        account_id,
        organization_id,
        country_iso_2
    from contracts_countries)
    union distinct
    (select
        account_id,
        organization_id,
        country_iso_2
    from revenue_countries)
),

final as (
    select
        a.account_id,
        a.organization_id,
        c.name as country_name,
        c.alpha_2 as country_iso_2,
        concat(
            case when cc.country_iso_2 is not null then 'cognism; ' else '' end,
            case when lc.country_iso_2 is not null then 'linkedin; ' else '' end,
            case when ctc.total_contract_count > 0 then 'admin_contract; ' else '' end,
            case when rc.revenue_in_usd > 0 then 'admin_revenue; ' else '' end
        ) as country_source_list,
        ctc.contract_product_list,
        round(coalesce(lc.employee_count, cc.total_employees_in_country),0) as estimated_employee_count, --linkedin has priority over cognism
        {% for primary_product_code in primary_product_codes %}
            rc.{{ primary_product_code }}_revenue,
        {% endfor %}
        rc.revenue_in_usd as last_2_months_revenue,
        {% for primary_product_code in primary_product_codes %}
            ctc.{{ primary_product_code }}_contracts,
        {% endfor %}
        ctc.total_contract_count as active_contracts,
        --logic for last enrichment date is based on the best source of the truth in terms of employee accuracy
        coalesce(lc.last_enrichment_date,cc.account_enrichment_date,ctc.last_contract_created_at,rc.last_revenue_date) as last_country_enrichment_date
    from spine as a
        left join countries as c
            on a.country_iso_2 = c.alpha_2
        left join cognism_countries as cc
            on
                a.account_id = cc.salesforce_account_id
                and c.alpha_2 = cc.country_iso_2
        left join linkedin_countries as lc
            on
                a.account_id = lc.account_id
                and c.alpha_2 = lc.country_iso_2
        left join contracts_countries as ctc
            on
                a.organization_id = ctc.organization_id
                and c.alpha_2 = ctc.country_iso_2
        left join revenue_countries as rc
            on
                a.organization_id = rc.organization_id
                and c.alpha_2 = rc.country_iso_2
    where c.name is not null
)

select
    {{ dbt_utils.generate_surrogate_key(['account_id','organization_id','country_name']) }} as unique_key,
    *
from final
