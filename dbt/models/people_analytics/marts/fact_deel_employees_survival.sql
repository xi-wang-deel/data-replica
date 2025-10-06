-- fact_deel_employees_survival

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'marts',
    tags = ['people'],
    )
}}

with num_employees as (
    select count(*) as num_employees from {{ ref('dim_deel_employees_duration') }}
),

daily_tally as (
    select
        duration_days,
        department_tier_2,
        count(*) as num_obs,
        sum(
            case
                when termination_type is not null then 1
                else 0
            end
        ) as terminations
    from {{ ref('dim_deel_employees_duration') }}
    group by all
),

cumulative_tally as (
    select
        duration_days,
        department_tier_2,
        num_obs,
        terminations,
        sum(num_obs) over (
            partition by department_tier_2
            order by duration_days asc
        ) as cumulative_obs,
        (select num_employees from num_employees) - coalesce(
            sum(num_obs) over (
                partition by department_tier_2
                order by duration_days asc rows between unbounded preceding and 1 preceding
            ), 0
        ) as at_risk
    from daily_tally
),

final as (
    select
        duration_days,
        department_tier_2,
        at_risk,
        num_obs,
        terminations,
        at_risk - terminations - coalesce(lead(at_risk, 1) over (
            partition by department_tier_2
            order by duration_days asc
        ), 0) as censored,

        exp(
            sum(ln(greatest(1 - case when at_risk > 0 then terminations / at_risk else 0 end, 0.0000001))) over (
                partition by department_tier_2
                order by duration_days asc rows between unbounded preceding and current row
            )
        ) as survival_probability,

        100 * (
            1 - exp(sum(ln(greatest(1 - case when at_risk > 0 then terminations / at_risk else 0 end, 0.0000001))) over (
                partition by department_tier_2
                order by duration_days asc rows between unbounded preceding and current row
            ))
        ) as termination_pct,

        sum(case when at_risk > 0 then terminations / at_risk else 0 end) over (
            partition by department_tier_2
            order by duration_days asc rows between unbounded preceding and current row
        ) as cumulative_hazard

    from cumulative_tally
    where terminations > 0
)


select
    {{ dbt_utils.generate_surrogate_key(['department_tier_2','duration_days'] ) }} as unique_key,
    *
from final
