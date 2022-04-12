{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

select
    legal_entity_id,
    legal_entity_name,
    year,
    contractor_profile_id,
    yearly_tax_amount_usd,
    yearly_tax_extra_amount_usd,
    yearly_tax_calculated_amount_usd,
    tax_form_id,
    tax_form_type,
    tax_form_1099s_id,
    tax_form_status,
    t1099_created_at,
    t1099_submitted_at,
    is_failed
from
    {{ ref('legal_entities_tax_1099_forms') }}

