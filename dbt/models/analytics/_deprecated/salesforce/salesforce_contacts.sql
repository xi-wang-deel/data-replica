{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "sales",
    tags = ["salesforce"],
    enabled = false
) }}

select
--OPPORTUNITY
    {{ dbt_utils.generate_surrogate_key(['o.opportunity_id', 'c.contact_id']) }} as unique_key,
    o.opportunity_id,
    o.stage_name,
    o.created_date as opportunity_created_date,
    o.type,
    --CONTACTS
    c.account_id,
    c.contact_id,
    c.contact_email,
    c.owner_id,
    c.contact_name,
    c.contact_status,
    c.last_login,
    c.last_login_google,
    c.last_login_password,
    c.last_login_totp,
    c.lead_source_details,
    c.lead_source_asset

from {{ ref('active_salesforce_contacts') }} as c

    left join {{ ref('active_salesforce_opportunities') }} as o --dev_TRANSFORMATION.DBT_SALESFORCE.active_salesforce_opportunities as o
        on c.account_id = o.account_id

order by 1
