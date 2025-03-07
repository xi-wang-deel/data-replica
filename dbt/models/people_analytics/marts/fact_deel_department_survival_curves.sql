-- fact_deel_department_survival_curves
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

with milestone_points as (
    -- First, unpivot your milestone data
    select
        department_tier_2,
        90 as survival_days,
        "3_month" as survival_probability
    from {{ ref('fact_deel_department_survival_milestones') }}
    union all

    select
        department_tier_2,
        180 as survival_days,
        "6_month" as survival_probability
    from {{ ref('fact_deel_department_survival_milestones') }}

    union all

    select
        department_tier_2,
        365 as survival_days,
        "12_month" as survival_probability
    from {{ ref('fact_deel_department_survival_milestones') }}

    union all

    select
        department_tier_2,
        545 as survival_days,
        "18_month" as survival_probability
    from {{ ref('fact_deel_department_survival_milestones') }}

    union all

    select
        department_tier_2,
        730 as survival_days,
        "24_month" as survival_probability
    from {{ ref('fact_deel_department_survival_milestones') }}
),

-- Add starting point (day 0 = 100% survival)
with_start_point as (
    select
        department_tier_2,
        0 as survival_days,
        1.0 as survival_probability
    from {{ ref('fact_deel_department_survival_milestones') }}

    union all

    select * from milestone_points
),

final as (
    select
        department_tier_2,
        round(survival_days / 30.0, 0) as survival_month, -- Convert to months
        survival_probability
    from with_start_point
    where
        department_tier_2 is not null
        and length(department_tier_2) > 0
    order by department_tier_2, survival_days
)

select
    {{ dbt_utils.generate_surrogate_key(['department_tier_2', 'survival_month'] ) }} as unique_key,

    *
from final
