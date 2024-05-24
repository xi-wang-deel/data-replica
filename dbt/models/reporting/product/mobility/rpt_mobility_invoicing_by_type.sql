-- rpt_mobility_invoicing_by_type.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    tags = ['daily']
) }}

with eor_invoices as (
    select
        invoice_id,
        invoice_issued_at,
        sum(mobility_revenue_usd) as mobility_revenue_usd,
        sum(immigration_fees_usd_split) as immigration_fees_usd_split,
        sum(documentation_fee_usd) as documentation_fee_usd,
        sum(mobility_management_fee_usd) as mobility_management_fee_usd,
        sum(expense_fees_usd) as expense_fees_usd
    from {{ ref('fact_eor_revenues') }}
    where mobility_revenue_usd > 300
    group by 1, 2
),

hr_agg as (
    select
        hr.invoice_id,
        hr.type,
        sum(hr.total_usd) as total_usd
    from
        {{ ref('fact_hourly_report') }} as hr
        left join {{ ref('fact_eor_revenues') }} as r
            on
                hr.invoice_id = r.invoice_id
                and hr.hourly_report_id = r.report_id
    where
        true
        and r.mobility_revenue_usd > 0
        and hr.type in (
            'mobility_immigration_processing_fee', 'mobility_immigration_work_permit', 'mobility_immigration_fast_track',
            'mobility_immigration_employer_transfer', 'mobility_immigration_renewal_extension',
            'mobility_immigration_nomad_visa', 'mobility_immigration_dependant', 'mobility_immigration_dependant_renewal',
            'mobility_immigration_package', 'mobility_immigration_visa_cancellation', 'mobility_business_visa_travel_letter',
            'mobility_business_visa_document_preparation', 'mobility_business_visa_issuance', 'mobility_immigration_consultation',
            'mobility_document_preparation', 'mobility_document_management', 'mobility_notification_general',
            'mobility_notification_change_of_employer', 'mobility_notification_prefecture_notification',
            'mobility_document_issuance', 'mobility_document_collection', 'mobility_document_a1_certificate',
            'mobility_expense_government_fees', 'mobility_expense_mail_transportation',
            'mobility_expense_printing', 'mobility_expense_translation', 'mobility_expense_other', 'off-cycle'
        )
    group by 1, 2
),

line_items as (
    select
        hr.invoice_id,
        object_agg(distinct hr.type, hr.total_usd) as line_items
    from hr_agg as hr
    group by 1
),

invoices as (
    select
        r.invoice_id,
        r.invoice_issued_at,
        q.quote_id,
        coalesce(q.related_ticket_type, pr.process_type_name, 'process off-platform') as related_ticket_type,
        hr.line_items,
        r.mobility_revenue_usd,
        r.immigration_fees_usd_split,
        r.documentation_fee_usd,
        r.mobility_management_fee_usd,
        r.expense_fees_usd
    from
        eor_invoices as r
        left join {{ ref('deel_mobility_quotes') }} as q
            on r.invoice_id = q.invoice_id
        left join {{ ref('deel_mobility_process_quotes') }} as pq
            on r.invoice_id = pq.invoice_id
        left join {{ ref('deel_mobility_processes') }} as pr
            on pq.process_id = pr.process_id
        left join line_items as hr
            on r.invoice_id = hr.invoice_id
)

select *
from invoices
