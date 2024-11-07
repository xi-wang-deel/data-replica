--rpt_outreach_emails.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['adhoc']
) }}

with
salesforce_user as (
    select * from {{ ref('salesforce_users') }}
),

final as (

    select
        oe.*,
        su.user_id
    from {{ ref('int_outreach_emails') }} as oe
        left join salesforce_user as su
            on oe.outreach_user_email = su.email


)

select * from final
