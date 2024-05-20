-- int_invoice_summary_reports.sql

{{
  config(
    materialized = 'table',
    schema = 'invoices',
    tags = ['daily']
  )
}}

with

summary_reports as (
    select
        *,
        array_contains('paid'::variant, input_invoice_statuses) as is_paid_in_input_statuses
    from {{ ref('stg_external_tables__invoice_summary_reports') }}
    where
        -- organization id was implemented on April 19, 2024, thus we won't have summary report data prior to this
        organization_id is not null
        -- we are not currently interested in reports generated using custom fields (we are ignoring them for now)
        -- rather than filtering for every look in Looker that we plan to build, we do the filtering here,
        -- at least for now
        and is_generated_using_custom_field_input = false
),

child_invoices as (
    select
        i.invoice_id,
        i.organization_id,
        i.team_id,
        i.contract_id,
        c.contract_oid,
        i.status,
        -- invoice status gets transformed in invoice summary reports
        -- this logic comes from Engineering, and duplicates the logic for data reports in the platform
        case
            when i.status = 'pending' and pc.status = 'overdue' then 'overdue'
            when i.status in ('preprocessing', 'pending') then 'due'
            else i.status
        end as status_transformed,
        i.created_at,
        -- this is the logic given by engineering
        -- COALESCE(pc.due, i.money_received_at, i.issued_at, NOW()) AS "dueDate"
        -- So, there should be a "current_timestamp" at the end of the coalesce. However, since
        -- we are dealing with historical data, the "current time" is when the invoice summary
        -- report was generated. We will deal with this in the next CTE.
        coalesce(pc.due_at, i.money_received_at, i.issued_at) as transformed_due_date,
        i.issued_at,
        i.paid_at,
        i.processed_at
    from {{ ref('base_invoices') }} as i
        left join {{ ref('stg_deel_public__invoices_payment_cycles') }} as ipc
            on i.invoice_id = ipc.invoice_id
        left join {{ ref('stg_deel_public__payment_cycle') }} as pc
            on
                ipc.payment_cycle_id = pc.payment_cycle_id
                and pc.status != 'deleted'
        left join {{ ref('stg_deel_public__contract') }} as c
            on i.contract_id = c.contract_id
    where
        i.is_parent_invoice = false
        and i.type != 'CREDIT_NOTE'
),

-- here we join summary report data with invoice data,
-- and then apply summary report input filters in the where clause on invoice data
joined_and_apply_input_filters as (
    select
        sr.*,
        -- see comment in CTE above about this coalesce
        coalesce(i.transformed_due_date, sr.created_at) as due_date,
        i.invoice_id,
        i.contract_id,
        i.contract_oid,
        i.organization_id as invoice_organization_id,
        i.team_id as invoice_team_id,
        i.issued_at,
        i.processed_at,
        i.paid_at,
        i.status,
        i.status_transformed
    from summary_reports as sr
        left join child_invoices as i
            on
                sr.organization_id = i.organization_id
                and array_contains(i.team_id::variant, sr.team_ids)
    where
        -- apply summary report input filters on invoice data
        --------------------------------------------------------

        -- input invoice statuses
        ---------------------------

        -- input filter on invoice status
        (
            sr.is_invoice_status_filter_used = false
            or (
                sr.is_invoice_status_filter_used = true
                and array_contains(i.status_transformed::variant, sr.input_invoice_statuses)
            )
        )
        -- if invoice statuses contains "paid", then we also need to filter invoices that have
        -- paid_at <= summary report created at, since we only want "paid" invoices that were
        -- paid at the time of the summary report generation
        and (
            sr.is_paid_in_input_statuses = false
            or (
                sr.is_paid_in_input_statuses = true
                and (i.status_transformed != 'paid' or i.paid_at <= sr.created_at)
            )

        )

        -- input date ranges
        -----------------------

        -- input filter on due date range
        and (
            sr.is_due_date_range_filter_used = false
            or (
                sr.is_due_date_range_filter_used = true
                and due_date between sr.input_due_date_range_from_at and sr.input_due_date_range_to_at
            )
        )
        -- input filter on issued date range
        and (
            sr.is_issued_date_range_filter_used = false
            or (
                sr.is_issued_date_range_filter_used = true
                and i.issued_at between sr.input_issued_date_range_from_at and sr.input_issued_date_range_to_at
            )
        )
        -- input filter on processed date range
        and (
            sr.is_processed_date_range_filter_used = false
            or (
                sr.is_processed_date_range_filter_used = true
                and i.processed_at between sr.input_processed_date_range_from_at and sr.input_processed_date_range_to_at
            )
        )
        -- input filter on paid date range
        and (
            sr.is_paid_date_range_filter_used = false
            or (
                sr.is_paid_date_range_filter_used = true
                and i.paid_at between sr.input_paid_date_range_from_at and sr.input_paid_date_range_to_at
            )
        )

        -- input contract filters
        ----------------------------

        -- input filter on contract oids
        and (
            sr.is_contract_oids_filter_used = false
            or (
                sr.is_contract_oids_filter_used = true
                and array_contains(i.contract_oid::variant, sr.input_contract_oids)
            )
        )
        -- input filter on contract ids
        and (
            sr.is_contract_ids_filter_used = false
            or (
                sr.is_contract_ids_filter_used = true
                and array_contains(i.contract_id::variant, sr.input_contract_ids)
            )
        )
),

final as (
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
        count(invoice_id) as num_invoices,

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
        num_results = num_invoices as is_counts_equal,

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
        array_agg(invoice_id) as platform_invoice_ids
    from joined_and_apply_input_filters
    group by all
)

select *
from final
