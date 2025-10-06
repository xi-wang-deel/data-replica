-- alert_salesforce_sync_errors_contact.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with errors as (
    select *
    -- This alert pulls from API error logs for Salesforce, which are not ingested into our analytical database
    from {{ source('api', 'salesforce_failures') }}
    where sf__object = 'Contact_contact'
    qualify rank() over (order by run_timestamp desc) = 1
),

alerts as (
    select distinct 1 as alert
    from {{ ref('alert_salesforce_sync_perc_contact') }}
),

final as (
    select
        errors.sf__error,
        count(*) as num_errors
    from errors
        cross join alerts
    where alerts.alert = 1
    group by 1
)

select *
from final
order by 2 desc
