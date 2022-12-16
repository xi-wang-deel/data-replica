{{ config(
    materialized = "view",
    schema = "deel_hr",
    tags = ["hourly", "transform"]
) }}

select
    -- IDs
    id as resource_id,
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
    -- Numerics
    -- Booleans
    is_synced,
    _fivetran_deleted,
    -- Dates
    -- Timestamps
    updated_at,
    created_at,
    _fivetran_synced,
    dbt_updated_at,
    dbt_valid_from,
    dbt_valid_to
    -- Semi-structured data
from {{ ref('deel_hr__resources_snapshot') }}