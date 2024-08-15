-- rpt_gainsight_disengaged_clients.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
) }}

-- TODO: Refactor into organization monthly model

with

stg_gainsight_deel__activity_timeline as (select * from {{ ref('stg_gainsight_deel__activity_timeline') }}),

stg_gainsight_deel__company_history as (select * from {{ ref('stg_gainsight_deel__company_history') }}),

activities as ( -- Get the Gainsight activities related to the disengaged clients definition
    select
        sf_account_id,
        activity_id,
        type_name,
        activity_date
    from stg_gainsight_deel__activity_timeline
    where type_name in (
        'Meeting', 'Email', 'Call',
        'Client Business Review',
        'Success Plan & Meeting',
        'Client Visit', 'Slack/Whatsapp'
    )
),

clients as ( -- Get all the clients in Gainsight that matches the conditions to be used for the metric
    select
        partition_date,
        sfdc_account_id as sf_account_id
    from stg_gainsight_deel__company_history
    where
        sf_account_id is not null
        and csm_journey_gc = 'CSM Owned'
        and last_month_saas_revenue_gc > 0
        and status = 'Active'
        and slack_channel_name_gc is null
),

spine as ( -- gets a monthly spine per SF Account from Gainsight with their respective last day of the month
    select
        date_trunc(month, dd.date - interval '1 day') as reporting_month,
        dd.date - interval '1 day' as last_day,
        ac.sf_account_id
    from {{ ref('dim_date') }} as dd
        left join clients as ac
            on ac.partition_date = last_day
    where
        dd.day = 1
        and dd.date <= current_date
        and dd.date > '2024-01-01'
),

final as ( -- For every month & SF Account get how long since last activity and define if is disengaged
    select
        {{ dbt_utils.generate_surrogate_key(['sp.reporting_month', 'sp.sf_account_id']) }} as id,
        sp.reporting_month,
        sp.last_day as reporting_day,
        sp.sf_account_id,
        max(ac.activity_date) as last_activity_date,
        datediff('day', last_activity_date, sp.last_day) as days_since_last_activity,
        (days_since_last_activity > 30) as is_disengaged
    from spine as sp
        left join activities as ac
            on
                sp.sf_account_id = ac.sf_account_id
                and sp.last_day >= ac.activity_date
    group by all
)

select * from final
