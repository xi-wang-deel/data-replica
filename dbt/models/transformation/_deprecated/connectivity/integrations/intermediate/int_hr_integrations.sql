-- int_hr_integrations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'integration_id',
    schema = 'product',
    tags = ['hourly'],
    enabled = false
  )
}}

/*
There was a major change in the data source in Nov '23, the primary key changed from integer to string
which resulted in false deleted rows where _fivetran_deleted = true (hard-deleted row) and integration_id was integer.
We received hr_integrations_map.csv that returns the new (string) and the old (integer) ID's that were deleted.
This model returns the current new integration_id's and the integer ones that were deleted to avoid duplicate rows.
*/

-- DEPRECATED: DO NOT USE!

-- integrations after the change, returning string integration_id's
with new_integrations as (
    select * exclude (is_gp_plugin_enabled, legal_entity_ids)
    from {{ ref('stg_deel_hr__integrations') }}
    where try_to_number(integration_id) is null
),

-- returns the first timestamp when an integration was updated to ready status (historical data present since 2022-11-21), only used here for old integrations
integration_activation as (
    select
        hr_integration_id,
        updated_at as activated_at
    from {{ ref('deel_hr__integrations_snapshot') }}
    where status = 'ready'
    qualify rank() over (partition by hr_integration_id order by dbt_valid_from asc) = 1
),

-- integrations before the change, returning integer integration_id's
-- if an integer integration_id changed to string, we return the new string integration_id
old_integrations as (
    select
        -- IDs
        i.integration_id,
        i.creator_profile_id,
        i.organization_id,

        -- Strings
        i.type,
        i.status,
        i.sync_status,
        i.category,

        -- Booleans
        i.is_time_off_plugin_enabled,
        i.is_enabled_notification_plugin,
        i.is_adjustment_pending_for_approval_enabled,
        i.is_contract_amendment_ready_to_sign_enabled,
        i.is_adjustment_contract_ready_to_sign_enabled,

        -- Timestamps
        i.created_at,
        i.updated_at,
        i.deleted_at,
        ia.activated_at, --for old integrations, use the activated_at date from the snapshot

        -- Semi-structured data
        i.settings
    from {{ ref('stg_deel_hr__integrations') }} as i
        left join integration_activation as ia
            on i.integration_id::text = ia.hr_integration_id::text
        left join {{ ref('stg_data_team__hr_integrations_map') }} as map_ids on i.integration_id = map_ids.old_integration_id
    where
        map_ids.old_integration_id is null -- don't appear in the mapping of old and new id to avoid duplicates
        and try_to_number(i.integration_id) is not null --only keep integrations that have an integer id
),

unioned as (
    select *
    from new_integrations
    union all
    select * from old_integrations
),

-- resources with provisioning enabled
latest_resources as (

    select
        resource_id,
        integration_id,
        type as resource_type,
        is_provisioning_enabled
    from {{ ref('stg_deel_hr__resources') }}
    where
        is_provisioning_enabled = true
        and resource_type = 'person' -- at the moment, it is the only type required
    qualify row_number() over (partition by integration_id order by created_at desc) = 1

),

-- organizations with workflows
workflows as (

    select
        organization_id,
        integration_name,
        is_org_using_workflow,
        workflow_created_at,
        workflow_deactivated_at
    from {{ ref('int_integrations_used_in_workflows') }}
    where integration_name = 'slack'  -- at the moment Slack is available

),

-- resources and workflows joined to integrations
joined as (

    select
        unioned.*,
        coalesce(latest_resources.is_provisioning_enabled, false) as is_provisioning_enabled,
        coalesce(workflows.is_org_using_workflow, false) as is_org_using_workflow

    from unioned
        left join latest_resources
            on unioned.integration_id = latest_resources.integration_id
        left join workflows            -- joins on the two fields below, since workflows have no integration_id    
            on unioned.organization_id = workflows.organization_id and unioned.type = workflows.integration_name

),

final as (

    select
        integration_id,
        organization_id,
        creator_profile_id,

        type,
        status,
        sync_status,
        category,

        is_time_off_plugin_enabled,
        is_enabled_notification_plugin,
        is_adjustment_pending_for_approval_enabled,
        is_contract_amendment_ready_to_sign_enabled,
        is_adjustment_contract_ready_to_sign_enabled,
        is_provisioning_enabled,
        is_org_using_workflow,

        created_at,
        updated_at,
        deleted_at,
        activated_at,

        settings

    from joined

)

select * from final
