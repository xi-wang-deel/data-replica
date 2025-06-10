-- alert_cs_reactivated_churned_organizations.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with

churned_organizations as (
    select distinct fsom.organization_id

    from
        {{ ref('fact_success_organization_monthly') }} as fsom

    where
        fsom.reporting_month = dateadd(month, -1, date_trunc(month, current_date))
        and fsom.is_churned_end_of_month
),

co_last_churn_month as (
    select
        co.organization_id,
        max(fsom.reporting_month) as last_churn_month

    from
        churned_organizations as co
        inner join {{ ref('fact_success_organization_monthly') }} as fsom
            on co.organization_id = fsom.organization_id

    where
        fsom.is_churning_end_of_month

    group by
        1
),

co_lcm_last_primary_products as (
    select
        co_lcm.organization_id,
        co_lcm.last_churn_month,
        fsom.saas_generating_primary_product_codes as last_primary_products

    from
        co_last_churn_month as co_lcm
        inner join {{ ref('fact_success_organization_monthly') }} as fsom
            on
                co_lcm.organization_id = fsom.organization_id
                and co_lcm.last_churn_month = dateadd(month, 2, fsom.reporting_month)
),

saas_revenue_streams as (
    select distinct
        revenue_stream_id

    from 
        {{ ref('dim_revenue_stream') }}

    where
        is_saas
),

-- In case past revenue is added to fact_revenues AFTER the retention tables run
-- (incorrectly flagging an organization as churned), we check again for SaaS revenue from 2 months ago onwards
-- (excluding current date)
saas_revenue_check as (
    select
        fr.organization_id,
        sum(fr.revenue_in_usd) as saas_revenue_usd

    from
        {{ ref('fact_revenues') }} as fr
        inner join saas_revenue_streams as srs
            on fr.revenue_stream_id = srs.revenue_stream_id

    where
        fr.revenue_date >= dateadd(month, -2, date_trunc(month, current_date))
        and fr.revenue_date < current_date
        and fr.revenue_in_usd is not null

    group by
        all
),

final as (
    select
        co_lcm_lpp.organization_id,
        do.name as organization_name,
        concat('https://admin.deel.network/organizations/', co_lcm_lpp.organization_id, '/overview') as admin_link,
        co_lcm_lpp.last_churn_month,
        co_lcm_lpp.last_primary_products,
        fr.revenue_date as return_date,
        sum(fr.revenue_in_usd) as return_amount,
        fr.primary_product_code as return_primary_product,
        dae.num_employees_enriched,
        do.account_owner_region,
        do.account_owner_sub_region,
        csm.name as csm_name,
        do.account_owner as account_owner_name

    from
        co_lcm_last_primary_products as co_lcm_lpp
        inner join {{ ref('dim_organization') }} as do
            on
                co_lcm_lpp.organization_id = do.organization_id
                and lower(do.account_owner_segment) = 'smb'
        inner join {{ ref('dim_account_enriched') }} as dae
            on
                co_lcm_lpp.organization_id = dae.organization_id
        inner join {{ ref('fact_revenues') }} as fr
            on
                co_lcm_lpp.organization_id = fr.organization_id
                and fr.revenue_date = current_date
        inner join saas_revenue_streams as srs
            on
                fr.revenue_stream_id = srs.revenue_stream_id
        inner join {{ ref('salesforce_users') }} as csm
            on
                do.csm_id = csm.user_id
        left join saas_revenue_check as src
            on 
                co_lcm_lpp.organization_id = src.organization_id

    -- If we detect SaaS revenue for the organization from 2 months ago onwards (excluding current date)
    -- we exclude it from the alert, as it's been incorrectly flagged as churned
    where
        src.organization_id is null

    group by
        all
)

select *

from final
