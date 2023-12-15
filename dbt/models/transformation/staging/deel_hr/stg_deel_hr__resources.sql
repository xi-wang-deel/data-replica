-- stg_deel_hr__resources.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly', 'transform']
) }}


-- id field changed from integer to string in Nov 2023, in the source table
-- and integer id's are moved into old_id field
with final as (
    select
        -- IDs
        id as resource_id,
        old_id::string as old_resource_id,
        integration_id,
        reference::string as reference,
        data:hourlyReportId::string as hourly_report_id,
        data:employeeId::string as employee_resource_id,
        iff(lower(type) = 'time_off', data:createdTimeOffs, null)::array as time_off_ids,

        -- Strings
        lower(type) as type,
        coalesce(
            data:error:sync:message,
            data:message,
            data:msg
        )::string as message,
        lower(data:provisioning:status::string) as provisioning_status,
        iff(provisioning_status = 'account_created', true, false) as is_provisioning_enabled,

        -- Numerics

        -- Booleans
        is_synced,
        iff(is_synced = true and lower(type) in ('scheduled_slack_notification', 'slack_notification'), true, false) as is_slack_notification_synced,
        _fivetran_deleted,
        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        _fivetran_synced,
        -- Semi-structured data
        data

    from {{ source('deel_hr', 'resources') }}
)

select *
from final
