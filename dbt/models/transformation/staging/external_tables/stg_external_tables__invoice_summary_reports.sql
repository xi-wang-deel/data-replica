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
        data['requestContext']['organization']['id']::number as organization_id,
        data
    from {{ source('external_tables', 'invoice_summary_reports') }}
    where report = 'invoices'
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
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['sr.file_name', 'sr.organization_id']) }} as invoice_summary_report_id,
        sr.organization_id,
        sr.data['requestContext']['teams'] as team_ids,

        -- Strings
        sr.file_name,
        sr.data['requestContext']['timezone'] as report_timezone,

        -- Numerics
        sr.data['output']['limit']::number as row_limit,
        sr.data['output']['total']::number as num_results,
        array_size(sr.data['output']['rows'])::number as num_rows,
        sr.data['output']['offset']::number as query_offset,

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
        sr.data['input']['contractIdsByName']['system'] as input_contract_ids,
        sr.data['input']['customFieldCountry'] as input_custom_field_countries,
        sr.data['input']['customFieldDept'] as input_custom_field_departments,
        sr.data['input']['customFieldLocation'] as input_custom_field_locations,
        sr.data['input']['customFieldMatch ID'] as input_custom_field_match_ids,

        -- Booleans
        num_results <= row_limit as is_all_results_lt_eq_limit,
        input_invoice_statuses is not null as is_invoice_status_filter_used,
        input_due_date_range_from_at is not null as is_due_date_range_filter_used,
        input_processed_date_range_from_at is not null as is_processed_date_range_filter_used,
        input_paid_date_range_from_at is not null as is_paid_date_range_filter_used,
        input_issued_date_range_from_at is not null as is_issued_date_range_filter_used,
        input_contract_oids is not null as is_contract_oids_filter_used,
        input_contract_ids is not null as is_contract_ids_filter_used,
        input_custom_field_countries is not null as is_custom_field_countries_filter_used,
        input_custom_field_departments is not null as is_custom_field_departments_filter_used,
        input_custom_field_locations is not null as is_custom_field_locations_filter_used,
        input_custom_field_match_ids is not null as is_custom_field_match_ids_filter_used
    from summary_reports as sr
        left join parameters_pivoted as pv
            on
                sr.file_name = pv.file_name
                and sr.organization_id = pv.organization_id
)

select *
from final
