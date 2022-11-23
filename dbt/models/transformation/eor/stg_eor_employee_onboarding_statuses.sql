{{ config(
    materialized = "table",
    schema = "dbt_public",
    tags = ["hourly", "eor"]
)
}}

select
    status_id,
    country,
    friendly_name,
    updated_at,
    parent_id,
    name,
    created_at,
    deleted_at
from
    {{ active_snapshot('eor_employee_onboarding_statuses_snapshot') }}

