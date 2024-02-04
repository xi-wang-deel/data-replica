-- stg_deel_hr__integrations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::text as integration_id,
        creatorreference as creator_profile_id,
        organizationreference as organization_id,

        -- Strings
        lower(type) as type,
        lower(status) as status,
        lower(settings['syncStatus']::string) as sync_status,
        case
            when lower(type) in ('bamboohr', 'bamboohrgp', 'hibob', 'workday', 'roots', 'personio')
                then 'hris'
            when lower(type) in ('lever', 'greenhouse', 'ashbyhq', 'workable')
                then 'ats'
            when lower(type) in ('expensify', 'skovik')
                then 'expense management'
            when lower(type) in ('slack')
                then 'company communications'
            when lower(type) in ('jumpcloud', 'googleworkspace', 'generic')
                then 'sso'
        end as category,

        -- Booleans
        case
            when lower(type) = 'bamboohr' and settings:timeOffPlugin:isEnabled::boolean = true
                then true
            when lower(type) = 'bamboohr' and settings:timeOffPlugin:isEnabled::boolean != true
                then false
            when lower(type) in ('roots', 'personio')
                then true
        end as is_time_off_plugin_enabled,
        settings:notificationPlugin:events is not null and settings:notificationPlugin:events != '{}' as is_enabled_notification_plugin,
        coalesce(settings['notificationPlugin']['events']['adjustmentPendingForApproval'] is not null, false)
            as is_adjustment_pending_for_approval_enabled,
        coalesce(settings['notificationPlugin']['events']['contractAmendmentReadyToSign'] is not null, false)
            as is_contract_amendment_ready_to_sign_enabled,
        coalesce(settings['notificationPlugin']['events']['contractReadyToSign'] is not null, false)
            as is_adjustment_contract_ready_to_sign_enabled,
        iff(
            settings:timeOffGPPlugin:isEnabled = true
            or settings:onboardingGPPlugin:isEnabled = true
            or settings:autoSyncPayslipGPPlugin:isEnabled = true
            or settings:otpGPPlugin:isEnabled = true,
            true, false
        ) as is_gp_plugin_enabled,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        iff(
            _fivetran_deleted = true,
            coalesce(deletedat, _fivetran_synced),
            null
        ) as deleted_at,
        activated_at,

        -- Semi-structured data
        settings

    from {{ source('deel_hr', 'integrations') }}
)

select *
from final
