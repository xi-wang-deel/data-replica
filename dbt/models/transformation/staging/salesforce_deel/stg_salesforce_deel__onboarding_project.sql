-- stg_salesforce_deel__onboarding_project

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with

final as (
    select
        -- IDs --
        id as onboarding_project_id,
        account_c as account_id,
        opportunity_c as opportunity_id,
        gainsight_success_plan_id_c as success_plan_id,

        -- Strings --
        lower(assignment_delay_reason_c) as assignment_delay_reason,
        lower(onboarding_journey_c) as onboarding_journey,
        lower(onboarding_status_c) as onboarding_status,
        lower(skill_record_c) as skill_record,
        lower(onboarding_manager_c) as onboarding_manager,

        -- Numbers --

        -- Booleans --

        -- Dates / Timestamps --
        created_date::date as created_date,
        created_date as created_timestamp,
        onboarding_assignment_date_c::date as onboarding_assignment_date,
        onboarding_assignment_date_c as onboarding_assignment_timestamp

    from {{ source('salesforce', 'onboarding_project_c') }}

    where
        not is_deleted
)

select *

from final