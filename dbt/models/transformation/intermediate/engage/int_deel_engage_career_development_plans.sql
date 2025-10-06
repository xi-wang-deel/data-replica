-- int_deel_engage_career_development_plans

{{ config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
) }}

with dev_plans as (
    select
        dp.development_plan_id,
        dp.organization_id,
        dp.title,
        coalesce(dp.development_plan_template_id is not null, false) as is_created_from_template,
        dp.development_plan_template_id,
        dp.start_date,
        dp.end_date
    from {{ ref('stg_deel_hr_suite__hris_organization_user_development_plans') }} as dp
    qualify row_number() over (partition by dp.development_plan_id order by dp.created_at desc) = 1
),

templates as (
    select
        dt.development_plan_templates_id as development_plan_template_id,
        dt.created_by_hris_organization_user_id as template_created_by_hris_organization_user_id
    from {{ ref('stg_deel_hr_suite__development_plan_templates') }} as dt
),

final as (
    select
        dp.development_plan_id,
        dp.organization_id,
        dp.title,
        dp.is_created_from_template,
        dp.development_plan_template_id,
        t.template_created_by_hris_organization_user_id,
        dp.start_date,
        dp.end_date
    from dev_plans as dp
        left join templates as t
            on dp.development_plan_template_id = t.development_plan_template_id
)

select * from final
