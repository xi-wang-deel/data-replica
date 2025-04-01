-- cih_organizations_products_countries

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}

-- org + month + product + country grain
with revenue_per_org_country_month as (
    select
        fr.organization_id,
        coalesce(lower(fr.primary_product_code), 'no_primary_product_attributed') as primary_product_code,
        coalesce(dc.contract_country, 'OTHER') as country_code,
        date_trunc(month, fr.revenue_date) as revenue_month,
        sum(fr.revenue_in_usd) as revenue_in_usd,
        count(distinct dc.contract_id) as contract_count
    from {{ ref('fact_revenues_base') }} as fr --todo update this to the CORE model org + product + country once its built
        left join {{ ref('int_contracts') }} as dc
            on fr.contract_id = dc.contract_id
    where date_trunc(month, fr.revenue_date) >= date_trunc(month, current_date) - interval '6 month'
    group by all
),

-- org + product + country grain
revenue_per_org_country as (
    select
        organization_id,
        primary_product_code,
        country_code,
        sum(revenue_in_usd) as actual_recurring_revenue_last_6_months,
        sum(case when revenue_month = date_trunc(month, dateadd('month', -1, current_date())) then revenue_in_usd else 0 end)
            as actual_recurring_revenue_last_month,
        sum(case when revenue_month = date_trunc(month, dateadd('month', -1, current_date())) then contract_count else 0 end) as contracts_last_month
    from revenue_per_org_country_month
    group by all
),

-- json column to be attached to the revenue_per_org_country to see the revenue growth over time
json_revenue as (
    select
        organization_id,
        primary_product_code,
        country_code,
        array_agg(object_construct(
            'month', to_char(revenue_month),
            'revenue', to_number(revenue_in_usd, 38, 2)
        )) as revenue_json
    from revenue_per_org_country_month
    group by all
),

-- order form with org + product + country grain
commit_country as (
    select
        o.organization_id,
        coalesce(lower(o.primary_product_code), 'no_primary_product_attributed') as primary_product_code,
        coalesce(case when o.country_name = 'United States Of America' then 'United States' else o.country_name end, 'Org Level Pricing')
            as of_country_name,
        c.alpha_2,
        case
            when o.country_name = 'Org Level Pricing' then 'Org Level Pricing'
            when c.alpha_2 is not null then 'Country'
            when o.country_name is null then 'Org Level Pricing'
            else 'Other'
        end as country_rule,
        coalesce(sum(o.committed_primary_recurring_quantity), 0) as committed_quantity,
        coalesce(sum(o.committed_recurring_revenue), 0) as committed_recurring_revenue
    from {{ ref('rpt_order_form_opportunity_product_country_monthly') }} as o
        left join {{ ref('dim_country') }} as c
            on
                of_country_name = c.name
                or o.country_name = c.webflow_name
    where o.reporting_month = (date_trunc(month, current_date) - interval '1 month')
    group by all

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['p.organization_id', 'p.primary_product_code','p.country_code']) }} as uid,
        p.*,
        j.revenue_json,

        -- some organizations dont have a commit value per country, so it will return at Org Level. We still need the actual value so that we can aggregate
        coalesce(actual_country.country_rule, estimated_country.country_rule) as country_rule,
        coalesce(actual_country.committed_quantity, estimated_country.committed_quantity) as committed_quantity,
        coalesce(actual_country.committed_recurring_revenue, estimated_country.committed_recurring_revenue) as committed_recurring_revenue
    from revenue_per_org_country as p
        left join json_revenue as j
            on
                p.organization_id = j.organization_id
                and p.primary_product_code = j.primary_product_code
                and p.country_code = j.country_code
        left join commit_country as actual_country
            on
                p.organization_id = actual_country.organization_id
                and p.primary_product_code = actual_country.primary_product_code
                and p.country_code = actual_country.alpha_2
        left join commit_country as estimated_country
            on
                p.organization_id = estimated_country.organization_id
                and p.primary_product_code = estimated_country.primary_product_code
                and estimated_country.country_rule = 'Org Level Pricing'

)

select *
from final
