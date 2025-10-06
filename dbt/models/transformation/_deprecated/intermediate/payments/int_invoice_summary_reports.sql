-- int_invoice_summary_reports.sql

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['daily'],
    enabled = false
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

summary_reports_invoice_details as (
    select
        reports.*,
        invoice.status,
        invoice.invoice_oid,
        invoice.accrued_holiday_amount,
        invoice.additional_fee_amount,
        invoice.allowance_amount,
        invoice.anytime_payroll_fee_amount,
        invoice.bonus_amount,
        invoice.commissions_amount,
        invoice.deductions_amount,
        invoice.deel_fees_amount,
        invoice.deposit_amount,
        invoice.employer_cost_amount,
        invoice.eor_foreign_currency_fees_amount,
        invoice.eor_health_insurance_fees_amount,
        invoice.eor_hofy_equipment_fees,
        invoice.eor_life_insurance_fees,
        invoice.eor_management_fees,
        invoice.eor_off_boarding_fees,
        invoice.eor_pension_fees,
        invoice.eor_setup_fees,
        invoice.eor_wet_ink_fees,
        invoice.expenses_amount,
        invoice.funding_amount,
        invoice.health_allowance,
        invoice.health_benefit,
        invoice.health_insurance_fee,
        invoice.management_fee,
        invoice.offboarding_fee,
        invoice.other_items_amount,
        invoice.overtime_amount,
        invoice.pension_amount,
        invoice.pension_fee,
        invoice.pro_rata_amount,
        invoice.setup_fee,
        invoice.severance_amount,
        invoice.shield_contractor_costs,
        invoice.signing_bonus,
        invoice.taxes_amount,
        invoice.tax_ruling,
        invoice.vat_adjustment,
        invoice.we_work_access_fees,
        invoice.withholding_tax_amount,
        invoice.work_amount,
        invoice.total_amount,
        -- Calculation of total for the check
        invoice.accrued_holiday_amount
        + invoice.additional_fee_amount
        + invoice.allowance_amount
        + invoice.anytime_payroll_fee_amount
        + invoice.bonus_amount
        + invoice.commissions_amount
        + invoice.deductions_amount
        + invoice.deel_fees_amount
        + invoice.deposit_amount
        + invoice.employer_cost_amount
        + invoice.eor_foreign_currency_fees_amount
        + invoice.eor_health_insurance_fees_amount
        + invoice.eor_hofy_equipment_fees
        + invoice.eor_life_insurance_fees
        + invoice.eor_management_fees
        + invoice.eor_off_boarding_fees
        + invoice.eor_pension_fees
        + invoice.eor_setup_fees
        + invoice.eor_wet_ink_fees
        + invoice.expenses_amount
        + invoice.funding_amount
        + invoice.health_allowance
        + invoice.health_benefit
        + invoice.health_insurance_fee
        + invoice.management_fee
        + invoice.offboarding_fee
        + invoice.other_items_amount
        + invoice.overtime_amount
        + invoice.pension_amount
        + invoice.pension_fee
        + invoice.pro_rata_amount
        + invoice.setup_fee
        + invoice.severance_amount
        + invoice.shield_contractor_costs
        + invoice.signing_bonus
        + invoice.taxes_amount
        + invoice.tax_ruling
        + invoice.vat_adjustment
        + invoice.we_work_access_fees
        + invoice.withholding_tax_amount
        + invoice.work_amount as total_recalc,
        round(total_recalc, 0) = round(invoice.total_amount, 0) as is_invoice_columns_match_total
    from summary_reports as reports
        left join {{ ref('stg_external_tables__invoice_summary_reports_extracted') }} as invoice
            on reports.file_name = invoice.file_name
    where invoice.invoice_oid is not null
),

invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_credit_notes')
    ]) }}
),

child_invoices as (
    select
        sr.*,
        i.invoice_id,
        i.invoice_oid,
        i.team_id,
        i.contract_id,
        c.contract_oid,
        i.status,
        i.amount,
        -- invoice status gets transformed in invoice summary reports
        -- this logic comes from Engineering, and duplicates the logic for data reports in the platform
        case
            when i.status = 'pending' and pc.status = 'overdue' then 'overdue'
            when i.status in ('preprocessing', 'pending') then 'due'
            else i.status
        end as status_transformed,
        i.created_at as invoice_created_at,
        -- this is the logic given by engineering
        -- COALESCE(pc.due, i.money_received_at, i.issued_at, NOW()) AS "dueDate"
        -- So, there should be a "current_timestamp" at the end of the coalesce. However, since
        -- we are dealing with historical data, the "current time" is when the invoice summary
        -- report was generated. We will deal with this in the next CTE.
        coalesce(pc.due_at, i.due_date, i.money_received_at, i.issued_at) as transformed_due_date,
        i.issued_at,
        i.paid_at,
        i.processed_at
    from summary_reports as sr
        left join invoices as i
            on
                sr.organization_id = i.organization_id
                and (array_contains(i.team_id::variant, sr.team_ids) or (i.team_id is null and i.contract_id < 0))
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
        and
        -- apply summary report input filters on invoice data
        --------------------------------------------------------

        -- input invoice statuses
        ---------------------------

        -- input filter on invoice status
        (
            sr.is_invoice_status_filter_used = false
            or (
                sr.is_invoice_status_filter_used = true
                and array_contains(status_transformed::variant, sr.input_invoice_statuses)
            )
        )
        -- if invoice statuses contains "paid", then we also need to filter invoices that have
        -- paid_at <= summary report created at, since we only want "paid" invoices that were
        -- paid at the time of the summary report generation
        and (
            sr.is_paid_in_input_statuses = false
            or (
                sr.is_paid_in_input_statuses = true
                and (status_transformed != 'paid' or i.paid_at <= sr.created_at)
            )

        )

        -- input date ranges
        -----------------------

        -- input filter on due date range
        and (
            sr.is_due_date_range_filter_used = false
            or (
                sr.is_due_date_range_filter_used = true
                and transformed_due_date between sr.input_due_date_range_from_at and sr.input_due_date_range_to_at
            )
        )
        -- input filter on issued date range
        and (
            sr.is_issued_date_range_filter_used = false
            or (
                sr.is_issued_date_range_filter_used = true
                and i.issued_at between sr.input_issued_date_range_from_at and least(sr.created_at, sr.input_paid_date_range_to_at)
            )
        )
        -- input filter on processed date range
        and (
            sr.is_processed_date_range_filter_used = false
            or (
                sr.is_processed_date_range_filter_used = true
                and i.processed_at between sr.input_processed_date_range_from_at and least(sr.created_at, sr.input_paid_date_range_to_at)
            )
        )
        -- input filter on paid date range
        and (
            sr.is_paid_date_range_filter_used = false
            or (
                sr.is_paid_date_range_filter_used = true
                and i.paid_at between sr.input_paid_date_range_from_at and least(sr.created_at, sr.input_paid_date_range_to_at)
            )
        )

        -- input contract filters
        ----------------------------

        -- input filter on contract oids
        and (
            sr.is_contract_oids_filter_used = false
            or (
                sr.is_contract_oids_filter_used = true
                and array_contains(c.contract_oid::variant, sr.input_contract_oids)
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

-- here we join summary report data with invoice data,
-- and then apply summary report input filters in the where clause on invoice data
joined_and_apply_input_filters as (
    select
        coalesce(sr.invoice_summary_report_id, i.invoice_summary_report_id) as invoice_summary_report_id,
        coalesce(sr.organization_id, i.organization_id) as organization_id,
        coalesce(sr.team_ids, i.team_ids) as team_ids,
        sr.invoice_oid as report_invoice_oid,
        coalesce(sr.file_name, i.file_name) as file_name,
        coalesce(sr.report_timezone, i.report_timezone) as report_timezone,
        coalesce(sr.row_limit, i.row_limit) as row_limit,
        coalesce(sr.num_results, i.num_results) as num_results,
        coalesce(sr.num_rows, i.num_rows) as num_rows,
        coalesce(sr.query_offset, i.query_offset) as query_offset,
        coalesce(sr.is_all_results_lt_eq_limit, i.is_all_results_lt_eq_limit) as is_all_results_lt_eq_limit,
        coalesce(sr.is_invoice_status_filter_used, i.is_invoice_status_filter_used) as is_invoice_status_filter_used,
        coalesce(sr.is_due_date_range_filter_used, i.is_due_date_range_filter_used) as is_due_date_range_filter_used,
        coalesce(sr.is_processed_date_range_filter_used, i.is_processed_date_range_filter_used) as is_processed_date_range_filter_used,
        coalesce(sr.is_paid_date_range_filter_used, i.is_paid_date_range_filter_used) as is_paid_date_range_filter_used,
        coalesce(sr.is_issued_date_range_filter_used, i.is_issued_date_range_filter_used) as is_issued_date_range_filter_used,
        coalesce(sr.is_contract_oids_filter_used, i.is_contract_oids_filter_used) as is_contract_oids_filter_used,
        coalesce(sr.is_contract_ids_filter_used, i.is_contract_ids_filter_used) as is_contract_ids_filter_used,
        coalesce(sr.is_generated_using_custom_field_input, i.is_generated_using_custom_field_input) as is_generated_using_custom_field_input,
        coalesce(sr.created_at, i.created_at) as created_at,
        coalesce(sr.input_due_date_range_from_at, i.input_due_date_range_from_at) as input_due_date_range_from_at,
        coalesce(sr.input_due_date_range_to_at, i.input_due_date_range_to_at) as input_due_date_range_to_at,
        coalesce(sr.input_processed_date_range_from_at, i.input_processed_date_range_from_at) as input_processed_date_range_from_at,
        coalesce(sr.input_processed_date_range_to_at, i.input_processed_date_range_to_at) as input_processed_date_range_to_at,
        coalesce(sr.input_paid_date_range_from_at, i.input_paid_date_range_from_at) as input_paid_date_range_from_at,
        coalesce(sr.input_paid_date_range_to_at, i.input_paid_date_range_to_at) as input_paid_date_range_to_at,
        coalesce(sr.input_issued_date_range_from_at, i.input_issued_date_range_from_at) as input_issued_date_range_from_at,
        coalesce(sr.input_issued_date_range_to_at, i.input_issued_date_range_to_at) as input_issued_date_range_to_at,
        coalesce(sr.input_invoice_statuses, i.input_invoice_statuses) as input_invoice_statuses,
        coalesce(sr.input_contract_oids, i.input_contract_oids) as input_contract_oids,
        coalesce(sr.input_contract_ids, i.input_contract_ids) as input_contract_ids,
        coalesce(i.transformed_due_date, sr.created_at) as due_date, -- see comment in CTE above about this coalesce
        i.amount as db_invoice_amount,
        sr.total_amount as report_invoice_amount,
        db_invoice_amount = report_invoice_amount as is_amount_equal,
        i.invoice_id as db_invoice_id,
        i.invoice_oid as db_invoice_oid,
        i.contract_id,
        i.contract_oid,
        i.team_id as invoice_team_id,
        i.issued_at,
        i.processed_at,
        i.paid_at,
        i.status,
        i.status_transformed
    from summary_reports_invoice_details as sr
        full join child_invoices as i
            on
                sr.invoice_oid = i.invoice_oid
                and sr.invoice_summary_report_id = i.invoice_summary_report_id
),

final as (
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
        max(num_rows) as num_rows,
        count(db_invoice_id) as num_db_invoices,
        count(report_invoice_oid) as num_report_invoices,
        sum(coalesce(db_invoice_amount, 0)) as db_invoice_amount_total,
        sum(coalesce(report_invoice_amount, 0)) as report_invoice_amount_total,
        db_invoice_amount_total = report_invoice_amount_total as is_total_amount_equal,
        coalesce(min(is_amount_equal), false) as is_amount_of_matched_equal,
        count(distinct file_name) as num_report_parts,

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
        num_results = num_db_invoices as is_counts_equal,

        -- Dates

        -- Timestamps
        min(created_at) as created_at,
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
        array_unique_agg(file_name) as file_names,
        array_agg(case when report_invoice_oid is null then db_invoice_oid end) within group (order by db_invoice_oid)
            as invoices_exist_only_in_db,
        array_agg(case when db_invoice_oid is null then report_invoice_oid end) within group (order by report_invoice_oid)
            as invoices_exist_only_in_report
    from joined_and_apply_input_filters
    group by all
)

select *
from final
