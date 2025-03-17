-- rpt_gainsight_disengaged_clients

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
) }}

-- TODO: Refactor into organization daily/monthly model

with

activities as ( -- Get the Gainsight activities related to the disengaged clients definition
    select
        sf_account_id as account_id,
        activity_id,
        type_name,
        activity_date
    from {{ ref('stg_gainsight_deel__activity_timeline') }}
    where type_name in (
        'Meeting', 'Email', 'Call',
        'Client Business Review',
        'Success Plan & Meeting',
        'Client Visit', 'Slack/WhatsApp'
    )
),

clients as ( -- Get all the clients in Gainsight that matches the conditions to be used for the metric
    select distinct
        ch.partition_date,
        do.organization_id,
        ch.sfdc_account_id as account_id,
        ch.csm_client_segment_gc,
        ch.last_month_saas_revenue_gc as last_month_saas_revenue
    from {{ ref('stg_gainsight_deel__company_history') }} as ch
        left join {{ ref('dim_organization') }} as do
            on ch.sfdc_account_id = do.account_id
    where
        ch.sfdc_account_id is not null
        -- and csm_journey_gc = 'CSM Owned' -- Used in old definition but might be asked to be included back
        -- and last_month_saas_revenue_gc > 0 -- Used in old definition but might be asked to be included back
        and lower(ch.status) = 'active'
        and ch.slack_channel_name_gc is null
    qualify
        row_number()
            over (partition by ch.partition_date, ch.sfdc_account_id order by ch.last_month_saas_revenue_gc desc nulls last, do.created_date desc)
        = 1
),

spine as ( -- Gets a daily spine per Organization with their Gainsight information
    select
        dd.date as reporting_date,
        ac.organization_id,
        ac.account_id,
        ac.csm_client_segment_gc,
        ac.last_month_saas_revenue
    from {{ ref('dim_date') }} as dd
        left join clients as ac
            on dd.date = ac.partition_date
    where
        dd.date <= current_date
        and dd.date >= '2024-01-01' -- Limit to 2024+
),

final as ( -- Provides organization disengaged status on daily level
    select
        {{ dbt_utils.generate_surrogate_key(['sp.reporting_date', 'sp.account_id']) }} as id,
        sp.reporting_date,
        sp.organization_id,
        sp.account_id,
        coalesce(sp.csm_client_segment_gc, 'no_segment_assigned') as csm_segment,
        sp.last_month_saas_revenue,
        max(ac.activity_date) as last_activity_date,
        max(iff(ac.type_name != 'Email', ac.activity_date, null)) as last_non_email_activity_date,
        datediff('day', last_activity_date, sp.reporting_date) as days_since_last_activity,
        datediff('day', last_non_email_activity_date, sp.reporting_date) as days_since_last_non_email_activity,
        (
            sp.reporting_date = current_date
            or extract(day from sp.reporting_date + interval '1 day') = 1
        ) as is_last_day_of_month_or_today,
        (
            sp.reporting_date = current_date
            or dayofweekiso(sp.reporting_date) = 7
        ) as is_last_day_of_week_or_today,

        (days_since_last_activity > 30) as is_disengaged_30_days,

        case
            when csm_segment = 'no_segment_assigned' then 45
            when csm_segment like '% Scale' then 45
            when csm_segment like '% L1' then 15
            when csm_segment like '% L3' then 45
            when csm_segment like '% L2' and sp.last_month_saas_revenue * 12 < 25000 then 45
            when csm_segment like '% L2' and sp.last_month_saas_revenue * 12 >= 25000 then 30
            when csm_segment like '% L2' then 45
        end as engagement_window_length,

        days_since_last_activity > engagement_window_length as is_disengaged,
        days_since_last_non_email_activity > engagement_window_length and not is_disengaged as is_low_engagement,
        not is_disengaged and not is_low_engagement as is_high_engagement

    from spine as sp
        left join activities as ac
            on
                sp.account_id = ac.account_id
                and sp.reporting_date >= ac.activity_date
    group by all
)

select * from final
