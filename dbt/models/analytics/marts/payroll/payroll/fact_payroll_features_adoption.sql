-- fact_payroll_features_adoption.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

with dim_date as (
    select distinct date as date
    from {{ ref('dim_date') }}
    where date between '2022-01-01' and current_date()
),

/*
  CTEs for cumulative sum of distinct entities per day
*/

active_gp_entities as (
    select
        date,
        count(distinct payroll_legal_entity_id) as count_active_gp_entities
    from {{ ref('fact_payroll_entities_activity') }}
    where experience_type = 'GP'
    group by 1
),

/* CTEs with features data */

/* Payroll report item templates feature */

feature_template as (
    select
        t.template_created_at::date as template_created_date,
        count(distinct t.payroll_legal_entity_id) as count_gp_entities_template_created
    from {{ ref('int_gp_report_template_rows') }} as t
    group by 1
),

cum_feature_template as (
    select
        dim_date.date,
        sum(feature_template.count_gp_entities_template_created) over (order by dim_date.date) as cum_gp_entities_template_created
    from dim_date
        left join feature_template
            on dim_date.date = feature_template.template_created_date
),

adoption_feature_template as (
    select
        cft.date,
        round(cft.cum_gp_entities_template_created / gpe.count_active_gp_entities, 4) as adoption_rate,
        cft.cum_gp_entities_template_created as adoption_rate_numerator,
        gpe.count_active_gp_entities as adoption_rate_denominator,
        'Payroll report item template' as feature_name,
        'GP active entity adoption rate' as adoption_metric_name,
        'client' as feature_users
    from cum_feature_template as cft
        left join active_gp_entities as gpe
            on cft.date = gpe.date
),

/* UNION ALL FEATURES
    Right now, table only have one feature.
    So the union all will be created with next feature data
    Union columns should be:
        - date from dim_date
        - adoption_rate
        - adoption_rate_numerator
        - adoption_rate_denominator
        - feature_name
        - adoption_metric_name
*/

union_all_features as (
    select *
    from adoption_feature_template
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['date', 'feature_name']) }} as unique_key,

        -- Strings
        feature_name,
        adoption_metric_name,
        feature_users,

        -- Numerics
        coalesce(adoption_rate, 0.0000) as adoption_rate,
        coalesce(adoption_rate_numerator, 0.00) as adoption_rate_numerator,
        coalesce(adoption_rate_denominator, 0.00) as adoption_rate_denominator,

        -- Booleans
        date = last_day(date, 'week') as is_last_day_week,
        date = last_day(date, 'month') as is_last_day_month,
        date = last_day(date, 'quarter') as is_last_day_quarter,
        date = last_day(date, 'year') as is_last_day_year,

        -- Dates
        date

        -- Timestamps

    from union_all_features
)

select *
from final
