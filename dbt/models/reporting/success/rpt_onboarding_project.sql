-- rpt_onboarding_project.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
) }}

with

onboarding_project as (
    select *

    from {{ ref('stg_salesforce_deel__onboarding_project') }}
),

final as (
    select
        -- IDs --
        op.onboarding_project_id,
        op.account_id,
        op.opportunity_id,
        op.success_plan_id,

        -- Strings --
        op.assignment_delay_reason,
        op.onboarding_journey,
        op.onboarding_status,
        op.skill_record,
        lower(iso.opportunity_owner_region) as opportunity_owner_region,
        lower(iso.opportunity_owner_sub_region) as opportunity_owner_sub_region,
        lower(iso.opportunity_owner_segment) as opportunity_owner_segment,
        case
            when lower(iso.opportunity_owner_region) in ('ams', 'latam', 'nam')
                then 'cedric byrd'
            when lower(iso.opportunity_owner_region) in ('emea')
                then 'james murphy'
            when lower(iso.opportunity_owner_region) in ('apac')
                then 'adam berry'
        end as onboarding_assignment_team,


        -- Numbers --
        datediff(day, op.created_date, op.onboarding_assignment_date) as days_to_assign,
        datediff(day, op.created_date, current_date) as days_since_creation,

        -- Booleans --
        coalesce(
            (
                op.onboarding_assignment_date is null
                and op.success_plan_id is null
            )
            -- Default dummy record used by the team, and its usage indicates that the onboarding project is unassigned
            or op.skill_record = 'a2t6q000004xuooua0',
            false
        ) as is_unassigned,
        coalesce(
            op.assignment_delay_reason is not null,
            false
        ) as has_assignment_delay_reason,
        coalesce(
            days_since_creation >= 1
            and is_unassigned,
            false
        ) as is_sla_breach,

        -- Dates --
        op.created_date,
        op.onboarding_assignment_date

    from
        onboarding_project as op
        left join {{ ref('int_salesforce_opportunities') }} as iso
            on op.opportunity_id = iso.opportunity_id
)

select *

from final
