-- fact_deel_it_acquisition_monthly.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "deel_it",
    tags = ["daily", "hofy"],
) }}

with mqls as (

    select
        date_trunc('month', marketing_qualified_at::date) as date_month,
        case
            when split(lead_source_category, '-')[1] = 'Partner'
                then 'Partner'
            when split(lead_source_category, '-')[0] = 'Inbound'
                then 'Inbound'
            when split(lead_source_category, '-')[0] = 'Outbound'
                then 'Outbound'
            when lead_source_category = 'Referral'
                then 'Inbound'
            else 'Outbound'
        end as customer_acquisition_channel_l1,
        '3. MQL Count' as metric_name,
        count(distinct lead_id) as metric_value
    from {{ ref('salesforce_prospects') }}
    where
        products_of_interest like '%Deel IT%'
        and marketing_qualified_at is not null
        and marketing_qualified_at::date > date('2024-09-15')
    group by all

),

sqls as (

    select
        date_trunc('month', sales_qualified_date)::date as date_month,
        case
            when split(opportunity_lead_source_category, '-')[1] = 'Partner'
                then 'Partner'
            when split(opportunity_lead_source_category, '-')[0] = 'Inbound'
                then 'Inbound'
            when split(opportunity_lead_source_category, '-')[0] = 'Outbound'
                then 'Outbound'
            when opportunity_lead_source_category = 'Referral'
                then 'Inbound'
            else 'Outbound'
        end as customer_acquisition_channel_l1,
        '5. SQL Count' as metric_name,
        count(*) as metric_value
    from {{ ref('int_salesforce_opportunities') }}
    where
        deal_type = 'Deel IT'
        and sales_qualified_date is not null
        and sales_qualified_date > date('2024-09-15')
    group by 1, 2, 3

),

wins as (

    select
        date_trunc('month', opportunity_close_date)::date as date_month,
        case
            when split(opportunity_lead_source_category, '-')[1] = 'Partner'
                then 'Partner'
            when split(opportunity_lead_source_category, '-')[0] = 'Inbound'
                then 'Inbound'
            when split(opportunity_lead_source_category, '-')[0] = 'Outbound'
                then 'Outbound'
            when opportunity_lead_source_category = 'Referral'
                then 'Inbound'
            else 'Outbound'
        end as customer_acquisition_channel_l1,
        '7. Win Count' as metric_name,
        count(*) as metric_value
    from {{ ref('int_salesforce_opportunities') }}
    where
        deal_type = 'Deel IT'
        and stage_name in ('Onboarding', 'Closed Won')
        and opportunity_close_date > date('2024-09-15')
    group by 1, 2, 3

),

pre_migration_history as (

    select
        customer_acquisition_channel_l1,
        date_month,
        metric_name,
        metric_value
    from {{ ref('stg_hofy_s3__acquisition_by_month') }}
    where metric_name in (
        '3. MQL Count',
        '5. SQL Count',
        '7. Win Count',
        '8. Avg F3M TCV (GBP)',
        '9. Total F3M TCV (GBP)',
        '10. Avg F3M Registered Users',
        '11. Avg TCV Per Equipped User'
    )
    and customer_acquisition_channel_l1 != 'All Channels'  -- We need to recompute this for the overlap

),

metrics_with_source as (

    select
        date_month,
        customer_acquisition_channel_l1,
        'deel' as source_system,
        metric_name,
        metric_value
    from mqls
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        'deel' as source_system,
        metric_name,
        metric_value
    from sqls
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        'deel' as source_system,
        metric_name,
        metric_value
    from wins
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        'hofy' as source_system,
        metric_name,
        metric_value
    from pre_migration_history

),

grouped_values as (

    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        sum(metric_value) as metric_value
    from metrics_with_source
    group by all

),

all_channels_result as (

    select
        date_month,
        'All Channels' as customer_acquisition_channel_l1,
        metric_name,
        sum(metric_value) as metric_value
    from metrics_with_source
    group by all

),

metrics_without_source as (

    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        metric_value
    from grouped_values
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        metric_value
    from all_channels_result

),

mql_conversion as (

    select
        mqls.date_month,
        mqls.customer_acquisition_channel_l1,
        '4. MQL Conversion' as metric_name,
        div0(sqls.metric_value, mqls.metric_value) as metric_value
    from metrics_without_source as mqls
        left join metrics_without_source as sqls
            on
                mqls.date_month = sqls.date_month
                and mqls.customer_acquisition_channel_l1
                = sqls.customer_acquisition_channel_l1
    where
        mqls.metric_name = '3. MQL Count'
        and sqls.metric_name = '5. SQL Count'

),

sql_conversion as (

    select
        sqls.date_month,
        sqls.customer_acquisition_channel_l1,
        '6. SQL Conversion' as metric_name,
        div0(wins.metric_value, sqls.metric_value) as metric_value
    from metrics_without_source as sqls
        left join metrics_without_source as wins
            on
                sqls.date_month = wins.date_month
                and sqls.customer_acquisition_channel_l1
                = wins.customer_acquisition_channel_l1
    where
        sqls.metric_name = '5. SQL Count'
        and wins.metric_name = '7. Win Count'

),

metrics_with_rates as (

    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        metric_value
    from metrics_without_source
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        metric_value
    from mql_conversion
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        metric_value
    from sql_conversion

),

final as (

    select
        {{
            dbt_utils.generate_surrogate_key([
                'date_month',
                'customer_acquisition_channel_l1',
                'metric_name'
            ])
        }} as unique_key,
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        metric_value
    from metrics_with_rates

)

select * from final
