-- cs_engagement.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with

daily_engagement as (
    select *
    from {{ ref('int_organization_engagement_daily') }}
    where is_active_in_month -- For engagement reporting we only care about active clients
),

final as (
    select
        -- IDs
        unique_key,
        organization_id,
        account_csm_id,

        -- Strings
        csm_client_segment_at_date,
        client_engagement_status,
        case -- This field will be used by Luke to track CSM engament performance
            when has_order_form
                then '5. Has Order Form'
            when client_engagement_status = 'golden_expanding'
                then '4. Golden / Expanding'
            when client_engagement_status in ('golden_growing', 'golden_flat')
                then '3. Golden / Not Expanding'
            when client_engagement_status in ('high_engagement', 'low_engagement')
                then '2. Engaged / Not Golden'
            when client_engagement_status = 'disengaged'
                then '1. Disengaged'
        end as csm_engagement_framework_status,

        -- Numerics
        engagement_window_length,
        days_since_last_activity,
        days_since_last_non_email_activity,
        case -- This field will be used by Luke to track CSM engament performance
            when has_order_form then 4
            when client_engagement_status = 'golden_expanding' then 3
            when client_engagement_status in ('golden_growing', 'golden_flat') then 2
            when client_engagement_status in ('high_engagement', 'low_engagement') then 1
            when client_engagement_status = 'disengaged' then 0
        end as csm_engagement_framework_score,

        -- Booleans
        is_week_last_day_or_now,
        is_month_last_day_or_now,
        is_quarter_last_day_or_now,
        is_year_last_day_or_now,
        is_disengaged,
        is_low_engagement,
        is_high_engagement,
        is_golden_organization,
        has_slack_channel,
        has_new_saas_primary_product_added,
        has_saas_expansion,
        has_order_form,

        -- Dates
        reporting_date,
        last_activity_date,
        last_non_email_activity_date

        -- Timestamps
        -- Semi-structured data
    from daily_engagement
)

select * from final
