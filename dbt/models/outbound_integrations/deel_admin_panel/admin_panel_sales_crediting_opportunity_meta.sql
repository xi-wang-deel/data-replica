-- admin_panel_sales_crediting_opportunity_meta.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_admin_panel',
    tags = ['deel_admin_panel', 'daily']
) }}

select
    opportunity_id,
    opportunity_owner_id,
    stage_name as opportunity_stage,
    global_payroll_solution_engineer_user_id,
    global_payroll_account_owner_id,
    peo_solutions_consultant_id,
    opportunity_hr_solutions_consultant_id
from {{ ref('stg_salesforce_deel__opportunities') }}
