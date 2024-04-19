-- stg_external_tables__invoice_summary_reports.sql

{{
  config(
    materialized = 'table',
    schema = 'external_tables',
    tags = ['daily']
  )
}}

with

summary_reports as (
    select
        file_name,
        data
    from {{ source('external_tables', 'invoice_summary_reports') }}
    where report = 'invoices'
),

-- data.output.parameters is an array of dictionaries with various key-value pairs.
-- The "type" of dictionary within the parameters array is not guaranteed, i.e. the array and its ordering is dynamic.
-- We want to extract the data for some dictionaries and ultimately have columns per dictionary.
-- Since parameters is an array, this is kind of complex:
--     1. We will first unnest the array to get 1 row per parameter
--     2. We then pivot on desired parameters to get 1 row per summary report with parameter columns
parameters_unnested as (
    select
        sr.file_name,
        f.value['name']::text as parameter_name,
        f.value['value']::text as parameter_value
    from summary_reports as sr,
        lateral flatten(sr.data['output']['parameters']) as f
),

-- Here we pivot unnested parameters into columns for a subset of desired parameters.
-- To add parameters, add the parameter "name" to the list in the pivot line below,
-- and follow the same pattern to add that parameter as a column
parameters_pivoted as (
    select
        file_name,
        "'createdAt'" as created_at --noqa: RF05
    from parameters_unnested
        pivot (max(parameter_value) for parameter_name in ('createdAt'))
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['sr.file_name']) }} as invoice_summary_report_id,

        -- Strings
        sr.file_name,

        -- Numerics
        sr.data['output']['limit']::number as row_limit,
        sr.data['output']['total']::number as num_results_returned,
        array_size(sr.data['output']['rows'])::number as num_rows_in_report,

        -- Booleans
        num_results_returned <= row_limit as is_all_results_in_report,

        -- Dates

        -- Timestamps
        to_timestamp_ntz(pv.created_at) as created_at,
        to_timestamp_ntz(sr.data['input']['dueDateRange']['fromDate']::text) as input_due_date_range_from_at,
        to_timestamp_ntz(sr.data['input']['dueDateRange']['toDate']::text) as input_due_date_range_to_at,
        to_timestamp_ntz(sr.data['input']['processedDateRange']['fromDate']::text) as input_processed_date_range_from_at,
        to_timestamp_ntz(sr.data['input']['processedDateRange']['toDate']::text) as input_processed_date_range_to_at,
        to_timestamp_ntz(sr.data['input']['paidDateRange']['fromDate']::text) as input_paid_date_range_from_at,
        to_timestamp_ntz(sr.data['input']['paidDateRange']['toDate']::text) as input_paid_date_range_to_at,
        to_timestamp_ntz(sr.data['input']['issuedDateRange']['fromDate']::text) as input_issued_date_range_from_at,
        to_timestamp_ntz(sr.data['input']['issuedDateRange']['toDate']::text) as input_issued_date_range_to_at,

        -- Semi-structured data
        sr.data['input']['invoiceStatuses'] as input_invoice_statuses,
        sr.data['input']['contractIdsByName']['real'] as input_contract_oids,
        sr.data['input']['contractIdsByName']['system'] as input_contract_ids
    from summary_reports as sr
        left join parameters_pivoted as pv
            on sr.file_name = pv.file_name
)

select *
from final
