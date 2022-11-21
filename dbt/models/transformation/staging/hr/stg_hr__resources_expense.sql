{{ config(
    materialized = "view",
    schema = "stg_hr",
    tags = ["hourly", "transform"]
) }}

select
    -- IDs
    id as resource_id,
    integration_id,
    reference as expensify_expense_id,
    data:hourlyReportId::string as hourly_report_id,
    data:employeeId::string as employee_resource_id,
    -- Strings
    type,
    data:error:sync:message::string as error_message,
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
from {{ ref('hr__resources_snapshot') }}
where type = 'EXPENSE' and created_at > '2022-08-01'