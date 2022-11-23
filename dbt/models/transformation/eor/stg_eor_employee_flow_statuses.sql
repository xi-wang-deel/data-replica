{{ config(
    materialized = "table",
    schema = "dbt_public",
    tags = ["hourly", "eor"]
)
}}

select
    eor_employee_onboarding_flow_id,
    eor_employee_onboarding_status_id
from
    {{ source('deel_public', 'eor_employee_flow_statuses') }}
where _fivetran_deleted = false
