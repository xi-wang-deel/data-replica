-- fact_payroll_features_adoption.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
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
        count(distinct iff(t.is_templated_deleted = false, t.payroll_legal_entity_id, null)) as count_template_gp_entities
    from {{ ref('int_payroll_report_template_rows') }} as t
    group by 1
),

cum_feature_template as (
    select
        dim_date.date,
        sum(feature_template.count_template_gp_entities) over (order by dim_date.date) as cum_template_gp_entities
    from dim_date
        left join feature_template
            on dim_date.date = feature_template.template_created_date
),

adoption_feature_template as (
    select
        cft.date,
        round(cft.cum_template_gp_entities / gpe.count_active_gp_entities, 4) as adoption_rate,
        'Payroll report item template' as feature_name,
        'GP entity adoption' as adoption_metric_name,
        'client' as feature_users
    from cum_feature_template as cft
        left join active_gp_entities as gpe
            on cft.date = gpe.date
),

/* UNION ALL FEATURES
    Right now, table only have one feature.
    So the union all will be created when adding the second feature
    Union columns should be:
        - date from dim_date
        - adoption rate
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
        {{ dbt_utils.generate_surrogate_key(['uaf.date', 'uaf.feature_name']) }} as unique_key,

        -- Strings
        uaf.feature_name,
        uaf.adoption_metric_name,
        uaf.feature_users,

        -- Numerics
        gpe.count_active_gp_entities,
        coalesce(cft.cum_template_gp_entities, 0) as cum_template_gp_entities,
        coalesce(uaf.adoption_rate, 0.0000) as adoption_rate,

        -- Booleans
        uaf.date = last_day(uaf.date, 'week') as is_last_day_week,
        uaf.date = last_day(uaf.date, 'month') as is_last_day_month,
        uaf.date = last_day(uaf.date, 'quarter') as is_last_day_quarter,
        uaf.date = last_day(uaf.date, 'year') as is_last_day_year,

        -- Dates
        uaf.date

        -- Timestamps

    from union_all_features as uaf
        left join active_gp_entities as gpe
            on uaf.date = gpe.date
        left join cum_feature_template as cft
            on uaf.date = cft.date
)

select *
from final
