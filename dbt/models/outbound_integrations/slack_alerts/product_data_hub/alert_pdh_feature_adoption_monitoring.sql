-- alert_pdh_feature_adoption_monitoring.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts', 'product_data_hub'],
) }}

with adoption_metrics as (
    select
        feature_name,
        reporting_date,
        metric_category,
        output_metric_name,
        output_metric
    from {{ ref('fact_organization_product_features_usage_daily') }}
),

adoption_today as (
    select
        reporting_date,
        feature_name,
        metric_category,
        output_metric_name,
        avg(output_metric) as avg_output_metric_today
    from adoption_metrics
    where reporting_date = current_date
    group by all
),

adoption_yesterday as (
    select
        feature_name,
        metric_category,
        output_metric_name,
        avg(output_metric) as avg_output_metric_yesterday
    from adoption_metrics
    where reporting_date = current_date - interval '1 day'
    group by all
),

adoption_comparison as (
    select
        t.reporting_date,
        t.feature_name,
        t.metric_category,
        t.output_metric_name,
        t.avg_output_metric_today,
        y.avg_output_metric_yesterday,
        case
            when y.avg_output_metric_yesterday = 0 or y.avg_output_metric_yesterday is null then null
            else (t.avg_output_metric_today - y.avg_output_metric_yesterday) / y.avg_output_metric_yesterday
        end as pct_change
    from adoption_today as t
        left join adoption_yesterday as y
            on
                t.feature_name = y.feature_name
                and t.output_metric_name = y.output_metric_name
)

select
    adoption_comparison.reporting_date as date,
    adoption_comparison.feature_name,
    adoption_comparison.metric_category,
    adoption_comparison.output_metric_name,
    df.data_team_ownership,
    df.is_golden_deel_feature as is_golden_deel_affected,
    concat(
        case
            when adoption_comparison.pct_change is null then 'N/A'
            when adoption_comparison.pct_change >= 0 then '+'
            else ''
        end,
        to_varchar(round(adoption_comparison.pct_change * 100, 1)), '% (',
        coalesce(to_varchar(round(adoption_comparison.avg_output_metric_yesterday, 3)), 'null'),
        ' -> ',
        coalesce(to_varchar(round(adoption_comparison.avg_output_metric_today, 3)), 'null'),
        ')'
    ) as dod_change_avg_output_metric,
    case
        when df.data_team_ownership = 'Connectivity Data Team' then 'S0585H9K1QB'
        when df.data_team_ownership = 'Data Payments Analytics' then 'S0585H3FYSF'
        when df.data_team_ownership = 'IC Data Analytics' then 'S0585MTS18A'
        when df.data_team_ownership = 'Deel HR, Engage & Onboarding' then 'S0585GWCPM1'
        when df.data_team_ownership in ('EOR Data Analytics', 'PEO Analytics', 'PEO Data Analytics', 'Benefits', 'Deel Talent') then 'S05886EF2E8'
        when df.data_team_ownership in ('Platform', 'Product Data Hub code owners') then 'S07T0112Q5U'
        when df.data_team_ownership = 'Customer Success' then 'S07FXJ5D6QY'
        when df.data_team_ownership = 'Payroll Analytics' then 'S058869LEKE'
    end as slack_user_id
from adoption_comparison
    left join {{ ref('dim_product_features') }} as df
        on adoption_comparison.feature_name = df.feature_name
where abs(adoption_comparison.pct_change) > 0.2
