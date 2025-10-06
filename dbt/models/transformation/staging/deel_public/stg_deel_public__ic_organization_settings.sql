-- stg_deel_public__ic_organization_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as ic_organization_settings_id,
        public_id,
        organization_id,
        approval_policy_id,


        -- Numerics
        milestone_reminder_due_days,
        payg_reminder_due_days,

        -- Booleans
        can_contractor_add_milestones,
        can_contractor_mark_milestones_as_complete,
        can_contractor_set_termination,
        enable_milestone_due_date_reminder as has_enabled_milestone_due_date_reminder,
        enable_payg_due_date_reminder as has_enabled_payg_due_date_reminder,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at


    from {{ source('deel_public_stream', 'ic_organization_settings') }}
    where "_meta/op" != 'd' and deleted_at is null
)

select *
from final
