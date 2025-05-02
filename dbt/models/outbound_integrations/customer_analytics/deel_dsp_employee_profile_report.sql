-- deel_dsp_employee_profile_report.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_analytics',
    tags = ['daily']
) }}

with dsp_report_base as (
    select * exclude deel_people_id
    from {{ ref('amazon_dsp_report_base') }}
)

select *
from dsp_report_base
order by contract_id
