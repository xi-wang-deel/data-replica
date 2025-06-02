-- alert_cs_reactivated_churned_organizations.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with

churned_organizations as (
    select distinct
        fsom.organization_id

    from
        {{ ref('fact_success_organization_monthly') }} as fsom

    where
        fsom.reporting_month = dateadd(month, -1, date_trunc(month, current_date))
        and fsom.is_churned_end_of_month
),

final as (
    select
        fr.organization_id,
        do.name as organization_name,
        fr.revenue_date,
        sum(fr.revenue_in_usd) as saas_revenue_usd

    from 
        {{ ref('fact_revenues') }} as fr
        inner join {{ ref('dim_revenue_stream') }} as drs
            on fr.revenue_stream_id = drs.revenue_stream_id
        inner join {{ ref('dim_organization') }} as do
            on fr.organization_id = do.organization_id
        inner join churned_organizations as co
            on fr.organization_id = co.organization_id

    where
        fr.revenue_date = current_date
        and drs.is_saas
        and lower(do.account_owner_segment) = 'smb'

    group by
        all
)

select *

from final
