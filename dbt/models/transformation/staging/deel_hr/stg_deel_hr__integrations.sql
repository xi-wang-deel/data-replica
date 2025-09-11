-- stg_deel_hr__integrations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

--
with renamed as (

    select
        -- IDs
        id::text as integration_id,
        creatorreference as creator_profile_id,
        organization_id::text as organization_id,

        -- Strings
        lower(type) as type,
        lower(status) as status,
        lower(parse_json(settings::varchar)['syncStatus']::string) as sync_status,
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
            when lower(type) = 'bamboohr' and parse_json(settings::varchar):timeOffPlugin:isEnabled::boolean = true
                then true
            when lower(type) = 'bamboohr' and parse_json(settings::varchar):timeOffPlugin:isEnabled::boolean != true
                then false
            when lower(type) in ('roots', 'personio')
                then true
        end as is_time_off_plugin_enabled,
        parse_json(settings::varchar):notificationPlugin:events is not null
        and parse_json(settings::varchar):notificationPlugin:events != '{}' as is_enabled_notification_plugin,
        coalesce(parse_json(settings::varchar)['notificationPlugin']['events']['adjustmentPendingForApproval'] is not null, false)
            as is_adjustment_pending_for_approval_enabled,
        coalesce(parse_json(settings::varchar)['notificationPlugin']['events']['contractAmendmentReadyToSign'] is not null, false)
            as is_contract_amendment_ready_to_sign_enabled,
        coalesce(parse_json(settings::varchar)['notificationPlugin']['events']['contractReadyToSign'] is not null, false)
            as is_adjustment_contract_ready_to_sign_enabled,
        iff(
            parse_json(settings::varchar):timeOffGPPlugin:isEnabled = true
            or parse_json(settings::varchar):onboardingGPPlugin:isEnabled = true
            or parse_json(settings::varchar):autoSyncPayslipGPPlugin:isEnabled = true
            or parse_json(settings::varchar):otpGPPlugin:isEnabled = true,
            true, false
        ) as is_gp_plugin_enabled,

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        -- Deleted at removed from source
        iff(
            "_meta/op" = 'd',
            _record_merged_at::timestamp_tz,
            null
        ) as deleted_at,
        activated_at::timestamp_tz as activated_at,

        -- Semi-structured data
        parse_json(settings::varchar) as settings

    from {{ source('deel_hr_stream', 'integrations') }}
    where deleted_at is null

),

flattened as (

    select
        renamed.integration_id,
        array_agg(distinct f.value:legalEntityId) as legal_entity_ids
    from renamed,
        lateral flatten(input => renamed.settings:onboardingGPPlugin:payGroupsMapping) as f
    group by 1
    having array_size(legal_entity_ids) > 0

),

final as (

    select
        renamed.integration_id,
        renamed.creator_profile_id,
        renamed.organization_id,
        flattened.legal_entity_ids,
        renamed.type,
        renamed.status,
        renamed.sync_status,
        renamed.category,
        renamed.is_time_off_plugin_enabled,
        renamed.is_enabled_notification_plugin,
        renamed.is_adjustment_pending_for_approval_enabled,
        renamed.is_contract_amendment_ready_to_sign_enabled,
        renamed.is_adjustment_contract_ready_to_sign_enabled,
        renamed.is_gp_plugin_enabled,
        renamed.created_at,
        renamed.updated_at,
        renamed.deleted_at,
        renamed.activated_at,
        renamed.settings

    from renamed
        left join flattened on renamed.integration_id = flattened.integration_id

)

select * from final
