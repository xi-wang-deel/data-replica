--hofy_equipments.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "deel_extra",
    tags = ["hourly"],
    persist_docs = {"relation": true, "columns": true}
) }}

select
    -- IDs
    hofy_equipment_id,
    assignment_id,
    variant_id,
    contract_id,

    -- Strings
    rental_term,
    brand,
    product_name,
    category,
    status,

    -- Numerics

    -- Booleans

    -- Timestamps
    monthly_invoicing_start_date,
    created_at,
    updated_at,
    collection_requested_at,
    delivered_at

    -- Semi-structured data
from
    {{ ref('stg_deel_public__hofy_equipment') }}
