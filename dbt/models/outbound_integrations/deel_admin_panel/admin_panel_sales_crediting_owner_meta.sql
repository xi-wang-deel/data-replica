-- admin_panel_sales_crediting_owner_meta.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_admin_panel',
    tags = ['deel_admin_panel', 'daily']
) }}


select
    user_date_id,
    crediting_owner_id,
    crediting_owner_manager,
    crediting_owner_name,
    crediting_owner_email,
    crediting_owner_job_title,
    crediting_role,
    partition_date
from {{ ref('int_sales_crediting_owner_meta') }}
