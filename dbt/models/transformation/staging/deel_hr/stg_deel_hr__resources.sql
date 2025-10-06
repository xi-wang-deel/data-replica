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
            when 'gp_expense' then parse_json(data::varchar):employeeReference::string
            -- there can be multiple emloyees inside timeOffs
            -- here taking the first element for the simplicity
            when 'gp_time_off' then parse_json(data::varchar):timeOffs[0]:employeeProviderId::string
        end as raw_gp_external_employee_id,

        -- gp_external_employee_id is the external employee_id of the client,
        -- hence different integrations can have the same id
        -- creating a surrogate key below based on integration_id
        iff(raw_gp_external_employee_id is not null, {{ dbt_utils.generate_surrogate_key(['raw_gp_external_employee_id', 'integration_id']) }}, null)
            as gp_external_employee_id,
        parse_json(data::varchar):hourlyReportId::string as hourly_report_id,
        parse_json(data::varchar):employeeId::string as employee_resource_id,
        iff(lower(type) = 'time_off', parse_json(data::varchar):createdTimeOffs, null)::array as time_off_ids,

        lower(type) as type,
        coalesce(
            parse_json(data::varchar):error:sync:message,
            parse_json(data::varchar):message,
            parse_json(data::varchar):msg
        )::string as message,
        lower(parse_json(data::varchar):provisioning:status::string) as provisioning_status,

        iff(provisioning_status = 'account_created', true, false) as is_provisioning_enabled,
        is_synced,
        -- error should not be empty string in JSON
        iff(
            is_synced = false
            and (
                (parse_json(data::varchar):error is not null and parse_json(data::varchar):error::varchar not in ('{}', ''))
                or (parse_json(data::varchar):message is not null and parse_json(data::varchar):message::varchar not in ('{}', ''))
            ),
            true, false
        ) as is_error,
        iff(is_synced = true and lower(type) in ('scheduled_slack_notification', 'slack_notification'), true, false) as is_slack_notification_synced,
        "_meta/op" != 'd' as _fivetran_deleted,

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        iff("_meta/op" = 'd', _record_merged_at, null) as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        parse_json(data::varchar) as data

    from {{ source('deel_hr_stream', 'resources') }}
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
