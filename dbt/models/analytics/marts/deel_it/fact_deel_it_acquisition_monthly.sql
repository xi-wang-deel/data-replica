-- fact_deel_it_acquisition_monthly.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with calendar as (

    select distinct
        date_month,
        hofy_quarter_start_date
    from {{ ref('int_deel_it_calender') }}

),

targets as (

    select
        calendar.date_month,
        target_values.channel_l1,
        target_values.cpl,
        target_values.mqls,
        target_values.mql_conversion / 100 as mql_conversion,
        target_values.sqls,
        target_values.sql_conversion / 100 as sql_conversion,
        target_values.wins,
        target_values.avg_account_revenue_f3m_gbp,
        target_values.revenue_gbp
    from {{ ref('targets_acquisition') }} as target_values
        left join calendar
            on target_values.date_quarter = calendar.hofy_quarter_start_date

),

cac as (

    select
        acq_costs.date_month,
        'All Channels' as customer_acquisition_channel_l1,
        '1. Blended CAC (GBP)' as metric_name,
        null as target_value,
        acq_costs.blended_cac_amount as metric_value
    from {{ ref('int_deel_it_customer_acquisition_cost') }} as acq_costs
    where acq_costs.blended_cac_currency = 'GBP'

),

mql_cost as (

    select
        mql_cost.date_month,
        'Inbound' as customer_acquisition_channel_l1,
        '2. Cost Per MQL (GBP)' as metric_name,
        targets.cpl as target_value,
        mql_cost.mql_cost_amount as metric_value
    from {{ ref('int_deel_it_marketing_lead_cost') }} as mql_cost
        left join targets
            on
                mql_cost.date_month = targets.date_month
                and targets.channel_l1 = 'Inbound'
    where mql_cost.mql_cost_currency = 'GBP'

),

mqls as (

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
        null as target_value,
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
        null as target_value,
        count(*) as metric_value
    from {{ ref('int_salesforce_opportunities') }}
    where
        deal_type = 'Deel IT'
        and sales_qualified_date is not null
        and sales_qualified_date > date('2024-09-15')
    group by 1, 2, 3, 4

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
        null as target_value,
        count(*) as metric_value
    from {{ ref('int_salesforce_opportunities') }}
    where
        deal_type = 'Deel IT'
        and stage_name in ('Onboarding', 'Closed Won')
        and opportunity_close_date > date('2024-09-15')
    group by 1, 2, 3, 4

),

api_wins as (

    select
        date_trunc(month, bookings.first_order_date) as date_month,
        '7. Win Count' as metric_name,
        bookings.customer_acquisition_channel_l1,
        null as target_value,
        count(distinct bookings.organization_id) as metric_value
    from {{ ref('fact_deel_it_bookings') }} as bookings
    where bookings.customer_acquisition_channel_l1 = 'Partner (API)'
    group by 1, 2, 3, 4

),

f3m_bookings_by_org as (

    select
        date_trunc(month, bookings.reporting_date) as reporting_month,
        bookings.organization_id,
        bookings.customer_acquisition_channel_l1,
        sum(bookings.tcv_gbp) as sum_f3m_tcv_gbp_per_org
    from {{ ref ('fact_deel_it_bookings') }} as bookings
    where bookings.is_within_org_first_3_months
    group by
        1, 2, 3

),

avg_f3m_bookings_by_channel as (

    select
        f3m_bookings_by_org.reporting_month as date_month,
        f3m_bookings_by_org.customer_acquisition_channel_l1,
        '8. Avg F3M TCV (GBP)' as metric_name,
        null as target_value,
        avg(f3m_bookings_by_org.sum_f3m_tcv_gbp_per_org) as metric_value
    from f3m_bookings_by_org
    group by 1, 2, 3, 4

),

booked_tcv_by_channel as (

    select
        date_trunc(month, bookings.reporting_date) as date_month,
        bookings.customer_acquisition_channel_l1,
        '9. Total F3M TCV (GBP)' as metric_name,
        null as target_value,
        sum(bookings.tcv_gbp) as metric_value
    from {{ ref('fact_deel_it_bookings') }} as bookings
    where bookings.is_within_org_first_3_months
    group by 1, 2, 3, 4

),

avg_f3m_users_equipped as (

    select
        date_trunc(month, orgs.first_order_date) as date_month,
        orgs.customer_acquisition_channel_l1,
        '10. Avg F3M Registered Users' as metric_name,
        null as target_value,
        avg(orgs.count_users_first_three_months) as metric_value
    from {{ ref('fact_deel_it_organizations') }} as orgs
    group by 1, 2, 3, 4

),

avg_tcv_per_equipped_user as (

    select
        date_trunc(month, orgs.first_order_date) as date_month,
        orgs.customer_acquisition_channel_l1,
        '11. Avg TCV Per Equipped User' as metric_name,
        null as target_value,
        avg(orgs.tcv_gbp_per_user_equipped) as metric_value
    from {{ ref('fact_deel_it_organizations') }} as orgs
    group by 1, 2, 3, 4

),

melted_table as (

    select
        date_month,
        'Inbound' as customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from cac
    union all
    select
        date_month,
        'Outbound' as customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from cac
    union all
    select
        date_month,
        'Partner' as customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from cac
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from mql_cost
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from mqls
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from sqls
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from wins
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from api_wins
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from avg_f3m_bookings_by_channel
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from booked_tcv_by_channel
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from avg_f3m_users_equipped
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from avg_tcv_per_equipped_user

),

all_channels as (

    select
        date_month,
        'All Channels' as customer_acquisition_channel_l1,
        metric_name,
        null as target_value,
        case
            when metric_name = '1. Blended CAC (GBP)' then avg(metric_value)
            when metric_name = '2. Cost Per MQL (GBP)' then avg(metric_value)
            when metric_name = '3. MQL Count' then sum(metric_value)
            when metric_name = '4. MQL Conversion' then avg(metric_value)
            when metric_name = '5. SQL Count' then sum(metric_value)
            when metric_name = '6. SQL Conversion' then avg(metric_value)
            when metric_name = '7. Win Count' then sum(metric_value)
            when metric_name = '8. Avg F3M TCV (GBP)' then avg(metric_value)
            when metric_name = '9. Total F3M TCV (GBP)' then sum(metric_value)
            when metric_name = '10. Avg F3M Registered Users' then avg(metric_value)
            when metric_name = '11. Avg TCV Per Equipped User' then avg(metric_value)
        end as metric_value
    from melted_table
    group by 1, 2, 3, 4

),

final_union as (

    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from melted_table
    where customer_acquisition_channel_l1 != 'All Channels'  -- Exclude All Channels to avoid double-counting
    union all
    select
        date_month,
        customer_acquisition_channel_l1,
        metric_name,
        target_value,
        metric_value
    from all_channels

),

final_filtered as (

    select * from final_union
    where
        date_month >= dateadd(month, -3, date_trunc(month, current_date()))
        and date_month <= date_trunc(month, current_date())
),

pre_migration_history as (

    select
        customer_acquisition_channel_l1,
        date_month,
        metric_name,
        metric_value
    from final_filtered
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
    and date_month <= date('2024-09-15')  -- Only include pre-migration data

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
