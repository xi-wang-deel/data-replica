-- stg_deel_hr__integrations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        i.id::text as integration_id,
        i.creatorreference as creator_profile_id,
        i.organizationreference as organization_id,

        -- Strings
        lower(i.type) as type,
        lower(i.status) as status,
        lower(i.settings['syncStatus']::string) as sync_status,
        case
            when lower(i.type) in ('bamboohr', 'bamboohrgp', 'hibob', 'workday', 'roots', 'personio')
                then 'hris'
            when lower(i.type) in ('lever', 'greenhouse', 'ashbyhq', 'workable')
                then 'ats'
            when lower(i.type) in ('expensify', 'skovik')
                then 'expense management'
            when lower(i.type) in ('slack')
                then 'company communications'
            when lower(i.type) in ('jumpcloud', 'googleworkspace', 'generic')
                then 'sso'
        end as category,

        -- Booleans
        case
            when lower(i.type) = 'bamboohr' and i.settings:timeOffPlugin:isEnabled::boolean = true
                then true
            when lower(i.type) = 'bamboohr' and i.settings:timeOffPlugin:isEnabled::boolean != true
                then false
            when lower(i.type) in ('roots', 'personio')
                then true
        end as is_time_off_plugin_enabled,
        coalesce(i.settings['notificationPlugin'] is not null, false) as is_enabled_notification_plugin,
        coalesce(i.settings['notificationPlugin']['events']['adjustmentPendingForApproval'] is not null, false)
            as is_adjustment_pending_for_approval_enabled,
        coalesce(i.settings['notificationPlugin']['events']['contractAmendmentReadyToSign'] is not null, false)
            as is_contract_amendment_ready_to_sign_enabled,
        coalesce(i.settings['notificationPlugin']['events']['contractReadyToSign'] is not null, false)
            as is_adjustment_contract_ready_to_sign_enabled,

        -- Timestamps
        i.createdat as created_at,
        i.updatedat as updated_at,
        iff(
            i._fivetran_deleted = true,
            coalesce(i.deletedat, i._fivetran_synced),
            null
        ) as deleted_at,
        i.activated_at,

        -- Semi-structured data
        i.settings

    from {{ source('deel_hr', 'integrations') }} as i
)

select *
from final
