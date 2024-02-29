-- gainsight_success_plan.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['gainsight']
  )
}}

with success_plan as (
    select *
    from {{ ref('int_gainsight_success_plan') }}
),

final as (
    select
        -- IDs
        success_plan_id,
        sf_owner_id,
        organization_id,
        entity_id,

        -- Strings
        success_plan_name,
        success_plan_country,
        success_plan_type,
        success_plan_status,
        current_status,
        entity_name,
        success_plan_url,
        prmpim_email,
        prm_1_email,
        prm_2_email,
        pim_1_email,
        pim_2_email,

        -- Numbers
        objective_closed_won,
        objective_open,
        objective_closed_lost,
        objective_total,
        task_open,
        task_closed,
        percent_complete,
        employees_onboarded_gp,
        employees_onboarded_eor,
        employees_onboarded_hris,
        employees_onboarded_ic,
        employees_onboarded_shield,
        employees_onboarded_peo,
        employees_onboarded_usp,
        days_onboarding_delay,

        -- Booleans
        is_created,
        is_open,
        is_due,
        is_overdue,
        is_cancelled,
        is_closed,
        is_onboarding_delayed,

        -- Timestamps
        start_date,
        due_date,
        created_date,
        closed_date,
        cancelled_date,
        actual_go_live_date,
        planned_go_live_date,

        -- Timestamps
        created_at,
        updated_at

    from success_plan
)

select *
from final
