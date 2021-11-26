{{ config(
    schema = "partnerships",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

select distinct
    slug_ref_code as partner_ref_code,
    point_of_contact as partnerships_manager
from raw.google_sheets.partner_pricebook

