{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    p._row as row_id,
    p.month,
    p.cycle,
    p.cycle_name,
    p.tab,
    p.country,
    p.core_ops_owner,
    p.eor_id,
    nullif(p.payroll_report_sent_, 'NA') as payroll_report_sent_,
    nullif(p.payroll_report_received, 'NA') as payroll_report_received,
    nullif(p.invoices_qa_d, 'NA') as invoices_qa_d,
    nullif(p.payment_qa, 'NA') as payment_qa,
    nullif(p.payslips_published, 'NA') as payslips_published,
    nullif(p.entity_score_per_cycle, 'NA') as entity_score_per_cycle
from
{{ source('google_sheets', 'pit_operational_tracking') }} as p


