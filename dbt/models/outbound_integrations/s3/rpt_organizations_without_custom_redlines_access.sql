-- rpt_organizations_without_custom_redlines_access.sql

{{ config(
    materialized = 'table',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_salesforce_reports']
) }}

with onboarding_opps as (
    select
        acc.organization_id,
        boolor_agg(so.opportunity_type = 'New Business') as is_new_business_opp,
        sum(li.line_item_quantity) as sum_line_item_quantity
    from {{ ref('salesforce_opportunity_line_items') }} as li
        left join {{ ref('salesforce_opportunities') }} as so
            on li.opportunity_id = so.opportunity_id
        left join {{ ref('salesforce_accounts') }} as acc
            on so.account_id = acc.account_id
    where
        li.product_code = 'EOR'
        and li.order_form_year = 'Year 1'
        and so.stage_name = 'Onboarding'
        and acc.organization_id is not null
    group by all
    having sum_line_item_quantity = 1
),

customers as (
    select distinct
        fom.reporting_month,
        fom.organization_id
    from {{ ref('fact_organization_monthly') }} as fom
        left join {{ ref('fact_organization_product_monthly') }} as fopm
            on
                fom.organization_id = fopm.organization_id
                and fom.reporting_month = fopm.reporting_month
                and fopm.primary_product_code = 'eor'
        left join onboarding_opps as oo
            on fom.organization_id = oo.organization_id
    where
        fom.reporting_month = date_trunc(month, current_date) - interval '1 month'
        and fom.organization_id != 'no_organization_attributed'
        and coalesce(fom.saas_revenue_usd_0m, 0) < 7500
        and coalesce(fopm.contracts_active_monthly, 0) -- active eor contracts
        + coalesce(oo.sum_line_item_quantity, 0) -- onboarding opps
        <= 1
),

final as (
    select organization_id
    from onboarding_opps
    where is_new_business_opp
    union all
    select organization_id
    from customers
)

select distinct organization_id
from final
