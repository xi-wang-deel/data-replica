-- alert_salesforce_sync_perc_lead.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with mqls_by_date as (
    select
        iauc.marketing_qualified_at::date as mql_date_snowflake,
        count(distinct iau.lead_id) as num_leads_snowflake,
        count(distinct c.id) as num_leads_salesforce,
        num_leads_salesforce / nullif(num_leads_snowflake, 0) as perc_updated
    from {{ ref('int_account_user_conversions') }} as iauc
        inner join {{ ref('int_account_users') }} as iau
            on
                iauc.account_user_id = iau.account_user_id
                and iau.contact_id is null
        -- we want to compare against the raw source for this alert, not the cleaned + filtered staging model
        left join {{ source('salesforce', 'lead') }} as c
            on
                iau.lead_id = c.id
                and iauc.marketing_qualified_at::date = c.sales_ready_lead_date_c::date
    where iauc.marketing_qualified_at > current_date - interval '30 days'
    group by 1
),

mqls_yesterday as (
    select perc_updated < 0.95 as has_anomaly_yesterday
    from mqls_by_date
    where mql_date_snowflake = current_date - interval '1 day'
),

final as (
    select mbd.*
    from mqls_by_date as mbd
        cross join mqls_yesterday as my
    where my.has_anomaly_yesterday = true
    order by 1 desc
)

select * from final
