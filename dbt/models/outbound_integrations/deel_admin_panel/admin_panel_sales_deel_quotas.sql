-- admin_panel_sales_deel_quotas.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_admin_panel',
    tags = ['deel_admin_panel', 'daily']
) }}

select
    unique_key,
    sf_user_id,
    quota_category,
    quota_sub_category,
    monthly_quota_weighting,
    monthly_quota_ramping,
    monthly_quota_value
from {{ ref('int_deel_sales_employee_quotas') }}
