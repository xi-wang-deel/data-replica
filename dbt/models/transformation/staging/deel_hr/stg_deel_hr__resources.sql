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
        case lower(type)
            when 'gp_employee' then reference::string
            when 'gp_expense' then data:employeeReference::string
            -- there can be multiple emloyees inside timeOffs
            -- here taking the first element for the simplicity
            when 'gp_time_off' then data:timeOffs[0]:employeeProviderId::string
        end as raw_gp_external_employee_id,

        -- gp_external_employee_id is the external employee_id of the client,
        -- hence different integrations can have the same id
        -- creating a surrogate key below based on integration_id
        iff(raw_gp_external_employee_id is not null, {{ dbt_utils.generate_surrogate_key(['raw_gp_external_employee_id', 'integration_id']) }}, null)
            as gp_external_employee_id,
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
        iff(
            is_synced = false,
            coalesce(
                data:message[0],
                data:message,
                data:error:sync:message,
                data:error:message
            )::string, null
        ) as error_message,
        lower(data:provisioning:status::string) as provisioning_status,

        -- Numerics

        -- Booleans
        iff(provisioning_status = 'account_created', true, false) as is_provisioning_enabled,
        is_synced,
        iff(
            is_synced = false
            and (
                (data:error is not null and data:error::varchar != '{}')
                or (data:message is not null and data:message::varchar != '{}')
            ),
            true, false
        ) as is_error,
        iff(is_synced = true and lower(type) in ('scheduled_slack_notification', 'slack_notification'), true, false) as is_slack_notification_synced,
        _fivetran_deleted,
        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        iff(_fivetran_deleted = true, _fivetran_synced, null) as deleted_at,
        _fivetran_synced,

        -- Semi-structured data
        data

    from {{ source('deel_hr', 'resources') }}
)

select * from final
