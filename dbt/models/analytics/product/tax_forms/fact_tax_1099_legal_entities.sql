{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

select
    legal_entity_id,
    legal_entity_name,
    organization_id,
    organization_name,
    client_name,
    client_email,
    tax_year,
    le_overall_status,
    array_all_statuses,
    total_forms,
    total_us_contractors,
    overall_submission_at
from
    {{ ref('legal_entities_details_tax_1099') }}

