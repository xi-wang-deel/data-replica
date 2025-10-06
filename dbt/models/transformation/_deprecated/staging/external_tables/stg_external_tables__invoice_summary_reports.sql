-- stg_external_tables__invoice_summary_reports.sql

{{
  config(
    materialized = 'table',
    unique_key = 'primary_key',
    schema = 'external_tables',
    tags = ['daily'],
    enabled = false
  )
}}

with

summary_reports as (
    select
        file_name,
        created_at,
        data['requestContext']['organization']['id']::number as organization_id,
        data
    from {{ source('external_tables', 'invoice_summary_reports') }}
    where
        report = 'invoices'
),

-- data.output.parameters is an array of dictionaries with various key-value pairs.
-- The "type" of dictionary within the parameters array is not guaranteed, i.e. the array and its ordering is dynamic.
-- We want to extract the data for some dictionaries and ultimately have columns per dictionary (i.e. per parameter).
-- Since parameters is an array, this is kind of complex:
--     1. We will first unnest the array to get 1 row per parameter
--     2. We then pivot on desired parameters to get 1 row per summary report with parameter columns, in the CTE below
parameters_unnested as (
    select
        sr.file_name,
        sr.organization_id,
        f.value['name']::text as parameter_name,
        f.value['value']::text as parameter_value
    from summary_reports as sr,
        lateral flatten(sr.data['output']['parameters']) as f
),

-- Here we pivot unnested parameters into columns for a subset of desired parameters.
-- To add parameters, add the parameter "name" to the list in the pivot line below,
-- and follow the same pattern to add that parameter as a column, i.e. the double
-- and single quote combination
parameters_pivoted as (
    select
        file_name,
        organization_id,
        "'createdAt'" as created_at --noqa: RF05
    from parameters_unnested
        pivot (max(parameter_value) for parameter_name in ('createdAt'))
),

final as (
    select
        -- Strings
        sr.file_name,
        sr.data['requestContext']['timezone']::text as report_timezone,

        -- Numerics
        sr.data['output']['limit']::number as row_limit,
        sr.data['output']['total']::number as num_results,
        array_size(sr.data['output']['rows'])::number as num_rows,
        sr.data['output']['offset']::number as query_offset,

        -- Dates

        -- Timestamps
        sr.created_at as report_created_at,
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
        array_sort(sr.data['input']['invoiceStatuses'], true) as input_invoice_statuses,
        array_sort(sr.data['input']['contractIdsByName']['real'], true) as input_contract_oids,
        array_sort(sr.data['input']['contractIdsByName']['system'], true) as input_contract_ids,

        -- IDs
        sr.organization_id,
        sr.data['requestContext']['teams'] as team_ids,
        {{ dbt_utils.generate_surrogate_key(['sr.file_name', 'sr.organization_id']) }} as primary_key,
        {{ dbt_utils.generate_surrogate_key(['row_limit', 'team_ids', 'report_timezone', 'sr.organization_id',
        'input_due_date_range_from_at || input_due_date_range_to_at', 'input_contract_ids',
        'input_invoice_statuses', 'input_issued_date_range_from_at || input_issued_date_range_to_at',
        'input_paid_date_range_from_at || input_paid_date_range_to_at', 'input_processed_date_range_from_at || input_processed_date_range_to_at',
        'input_contract_oids', 'num_results', 'date_trunc(hour, to_timestamp_ntz(pv.created_at))']) }}
            as invoice_summary_report_id,

        -- Booleans
        num_results <= row_limit as is_all_results_lt_eq_limit,
        input_invoice_statuses is not null as is_invoice_status_filter_used,
        input_due_date_range_from_at is not null as is_due_date_range_filter_used,
        input_processed_date_range_from_at is not null as is_processed_date_range_filter_used,
        input_paid_date_range_from_at is not null as is_paid_date_range_filter_used,
        input_issued_date_range_from_at is not null as is_issued_date_range_filter_used,
        input_contract_oids is not null as is_contract_oids_filter_used,
        input_contract_ids is not null as is_contract_ids_filter_used,
        -- if any input parameters contain "customField" then report was generated with custom fields
        array_to_string(object_keys(sr.data['input']), ' ') ilike '%customField%' as is_generated_using_custom_field_input
    from summary_reports as sr
        left join parameters_pivoted as pv
            on
                sr.file_name = pv.file_name
                and (sr.organization_id is null or sr.organization_id = pv.organization_id)
)

select *
from final
