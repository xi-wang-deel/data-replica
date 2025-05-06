-- fact_invoice_summary_reports.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily'],
    enabled = false
) }}

select
    -- IDs
    invoice_summary_report_id,
    organization_id,
    team_ids,

    -- Strings
    report_timezone,

    -- Numerics
    row_limit,
    num_results,
    num_rows,
    num_db_invoices,
    num_report_invoices,
    db_invoice_amount_total,
    report_invoice_amount_total,
    is_total_amount_equal,
    is_amount_of_matched_equal,
    num_report_parts,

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
    file_names,
    invoices_exist_only_in_db,
    invoices_exist_only_in_report
from {{ ref('int_invoice_summary_reports') }}
