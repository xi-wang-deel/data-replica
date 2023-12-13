-- int_hr_integrations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'integration_id',
    schema = 'product',
    tags = ['hourly']
  )
}}

/*
There was a major change in the data source in Nov '23, the primary key changed from integer to string
which resulted in false deleted rows where _fivetran_deleted = true (hard-deleted row) and integration_id was integer.
We received hr_integrations_map.csv that returns the new (string) and the old (integer) ID's that were deleted.
This model returns the current new integration_id's and the integer ones that were deleted to avoid duplicate rows.
*/

-- integrations after the change, returning string integration_id's
with new_integrations as (
    select *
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

final as (
    select *
    from new_integrations
    union all
    select * from old_integrations
)

select * from final
