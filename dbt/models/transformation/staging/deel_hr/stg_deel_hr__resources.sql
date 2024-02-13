-- stg_deel_hr__resources.sql

{{ config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly', 'transform']
) }}


with renamed as (

    select
        id as resource_id,

        -- id field changed from integer to string in Nov 2023, in the source table
        -- and integer id's are moved into old_id field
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

        lower(type) as type,
        coalesce(
            data:error:sync:message,
            data:message,
            data:msg
        )::string as message,
        lower(data:provisioning:status::string) as provisioning_status,

        iff(provisioning_status = 'account_created', true, false) as is_provisioning_enabled,
        is_synced,
        -- error should not be empty string in JSON
        iff(
            is_synced = false
            and (
                (data:error is not null and data:error::varchar not in ('{}', ''))
                or (data:message is not null and data:message::varchar not in ('{}', ''))
            ),
            true, false
        ) as is_error,
        iff(is_synced = true and lower(type) in ('scheduled_slack_notification', 'slack_notification'), true, false) as is_slack_notification_synced,
        _fivetran_deleted,

        created_at,
        updated_at,
        iff(_fivetran_deleted = true, _fivetran_synced, null) as deleted_at,
        _fivetran_synced,

        data

    from {{ source('deel_hr', 'resources') }}
),

final as (

    select
        -- IDs
        resource_id,
        old_resource_id,
        integration_id,
        reference,
        raw_gp_external_employee_id,
        gp_external_employee_id,
        hourly_report_id,
        employee_resource_id,
        time_off_ids,

        -- Strings
        type,
        provisioning_status,
        message,
        -- error stored in different JSON objects and paths
        iff(
            is_error,
            coalesce(
                data:message[0],
                data:message,
                try_parse_json(data:error:sync:message):error,
                data:error:sync:message,
                data:error:message
            )::string, null
        ) as error_message,

        -- Numerics

        -- Booleans
        is_provisioning_enabled,
        is_synced,
        is_error,
        is_slack_notification_synced,
        _fivetran_deleted,
        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced,

        -- Semi-structured data
        data

    from renamed

)

select * from final
