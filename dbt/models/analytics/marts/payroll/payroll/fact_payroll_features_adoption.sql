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
gp_entities as (
    select
        e.first_payroll_cycle_generated_at::date as first_payroll_cycle_generated_date,
        count(e.payroll_legal_entity_id) as count_gp_entities
    from {{ ref('dim_gp_entities') }} as e
    where e.first_payroll_cycle_generated_at is not null
    group by 1
),

cum_gp_entities as (
    select
        dim_date.date,
        sum(gp_entities.count_gp_entities) over (order by dim_date.date) as cum_gp_entities
    from dim_date
        left join gp_entities
            on dim_date.date = gp_entities.first_payroll_cycle_generated_date
),

/* CTEs with features data */

/* Payroll report item templates feature */

feature_template as (
    select
        t.template_created_at::date as template_created_date,
        count(distinct iff(t.is_templated_deleted = false, t.payroll_legal_entity_id, null)) as count_gp_entities
    from {{ ref('int_payroll_report_template_rows') }} as t
    group by 1
),

cum_feature_template as (
    select
        dim_date.date,
        sum(feature_template.count_gp_entities) over (order by dim_date.date) as cum_gp_entities
    from dim_date
        left join feature_template
            on dim_date.date = feature_template.template_created_date
),

adoption_feature_template as (
    select
        cft.date,
        round(cft.cum_gp_entities/cge.cum_gp_entities, 4) as adoption_rate,
        'Payroll report item template' as feature_name,
        'GP entity adoption' as adoption_metric_name,
        'client' as feature_users
    from cum_feature_template as cft
        left join cum_gp_entities as cge
            on cft.date = cge.date
),

/* UNION ALL FEATURES
    Right now, table only have one. SO it is a cte for future uses
    Schema should be:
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
        {{ dbt_utils.generate_surrogate_key(['date', 'feature_name']) }} as unique_key,

        -- Strings
        feature_name,
        adoption_metric_name,
        feature_users,

        -- Numerics
        adoption_rate,

        -- Booleans
        date = last_day(date, 'month') as is_last_day_month,
        date = last_day(date, 'week') as is_last_day_week,
        date = last_day(date, 'quarter') as is_last_day_quarter,
        date = last_day(date, 'year') as is_last_day_year,

        -- Dates
        date

        -- Timestamps

    from union_all_features
)

select *
from final
