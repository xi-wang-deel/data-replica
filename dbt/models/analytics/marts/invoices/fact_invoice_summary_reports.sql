-- fact_invoice_summary_reports.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'invoices',
    tags = ['daily']
) }}

select
    -- IDs
    invoice_summary_report_id,
    organization_id,
    team_ids,

    -- Strings
    file_name,
    report_timezone,

    -- Numerics
    row_limit,
    num_results,
    num_rows,
    query_offset,
    num_invoices,

    -- Booleans
    is_all_results_lt_eq_limit,
    is_invoice_status_filter_used,
    is_due_date_range_filter_used,
    is_processed_date_range_filter_used,
    is_paid_date_range_filter_used,
    is_issued_date_range_filter_used,
    is_contract_oids_filter_used,
    is_contract_ids_filter_used,
    is_generated_using_custom_field_input,
    is_counts_equal,

    -- Dates

    -- Timestamps
    created_at,
    input_due_date_range_from_at,
    input_due_date_range_to_at,
    input_processed_date_range_from_at,
    input_processed_date_range_to_at,
    input_paid_date_range_from_at,
    input_paid_date_range_to_at,
    input_issued_date_range_from_at,
    input_issued_date_range_to_at,

    -- Semi-structured data
    input_invoice_statuses,
    input_contract_oids,
    input_contract_ids,
    platform_invoice_ids
from {{ ref('int_invoice_summary_reports') }}
