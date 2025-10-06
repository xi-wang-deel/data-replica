-- int_credit_control.sql

{{
  config(
    materialized = 'table',
    unique_key = 'primary_key',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with overdue_invoices as (
    select
        org.organization_id,
        contract.contract_type,
        org.name as organization_name,
        org.screening_status,
        org.is_contractor_payout_blocked,
        org.is_deposit_refund_blocked,
        org.has_entities_w_gp_early_payouts_allowed,
        org.has_entities_w_gp_notifications_enabled,
        org.has_entities_w_eor_early_payouts_allowed,
        org.has_entities_w_eor_notifications_enabled,
        org.has_blocked_withdrawals_from_balance,
        org.is_written_off,
        org.credit_score_probability,
        'https://admin.deel.network/organizations/' || org.organization_id || '/overview' as admin_org_link,
        org.csm,
        child_invoice.status as invoice_status,
        coalesce(
            iff(
                child_invoice.payment_method_type = 'push',
                child_invoice.money_received_at, coalesce(child_invoice.paid_at, child_invoice.money_received_at)
            ), current_date
        )::date as paid_or_current_date,
        datediff(day, child_invoice.due_date, paid_or_current_date) - coalesce(org.netx_days_until_payment_due, 0) as current_overdue_days_cnt,
        dateadd('day', coalesce(org.netx_days_until_payment_due, 0), child_invoice.due_date)::date as modified_due_date,
        org.netx_type,
        child_invoice.admin_dash_link as admin_invoice_dash_link,
        child_invoice.invoice_id,
        child_invoice.issued_at,
        shield.shield_agreement_datum_id,
        coalesce(child_invoice.payment_method_type, 'unpaid') as payment_method_type_group,
        child_invoice.status,
        case
            when shield.shield_agreement_datum_id is not null then 'Shield' else coalesce(pc.product_category, pc2.product_category, 'Deel Fee')
        end as product_category,
        coalesce(ic.invoice_category, 'Deel Fee') as invoice_category,
        child_invoice.type as invoice_type,
        child_invoice.amount_usd
    from {{ ref('int_child_invoices') }} as child_invoice
        left join {{ ref('int_payment_statements') }} as parent_invoice
            on child_invoice.parent_invoice_id = parent_invoice.invoice_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield
            on child_invoice.contract_id = shield.contract_id
        left join {{ ref('base_organization') }} as org
            on child_invoice.organization_id = org.organization_id
        left join {{ ref('int_contracts') }} as contract
            on child_invoice.contract_id = contract.contract_id
        left join {{ ref('stg_deel_payments__invoice_category') }} as ic
            on child_invoice.type = ic.invoice_type
        left join {{ ref('stg_deel_payments__product_category') }} as pc
            on contract.contract_type = pc.contract_type

        -- Fall back to the invoice's type if its contract type is not conclusive
        left join {{ ref('stg_deel_payments__product_category') }} as pc2
            on child_invoice.type = pc2.contract_type
    where
        true
        and child_invoice.amount > 0
        and child_invoice.status in ('paid', 'pending', 'processing')
        and (child_invoice.is_payable_off_platform = false or child_invoice.is_payable_off_platform is null)
        and modified_due_date < current_date
        and child_invoice.organization_id not in (
            34305, 5295, 43460, 61200, 77273, 33102,
            124533, 62302, 46029, 109723, 52773, 13036
        )     -- 34305, // Deel QA 5295, // QA_The Avengers 43460, // rabia prod 61200, // Test Org23 77273,
        -- // Embedded Payroll Test 33102, // Company Test Inc, 124533, // ProdSecTest, 62302, // Pat Prod Test
        -- 46029, // Zaim- Test, 109723, //TESTING - HRX Global, 52773, // OAytons TEST, 13036, // Test Yeam

        -- We don not cover ICs, because technically we do not pay to ICs in advance if client didn't make a payment to us
        -- So, for now, we assume that there is no debt
        and (child_invoice.contract_id > 0 or child_invoice.contract_id in (
            -226, -227, -228, -229, -232,
            -233, -235, -236, -241, -234,
            -242, -243, -250, -244, -246
        ))
        and (
            shield.shield_agreement_datum_id is not null
            or contract.contract_type not in (
                'milestones',
                'time_based',
                'ongoing_time_based',
                'pay_as_you_go_time_based',
                'commission',
                'payg_milestones',
                'payg_tasks',
                'shield_msa'
            )
        )
        and child_invoice.due_date <= dateadd(day, coalesce(org.netx_days_until_payment_due + 1, 1), child_invoice.due_date)
        and iff(payment_method_type_group = 'pull' and child_invoice.status = 'processing', true, false) = false
),

overdue_invoices_history as (
    select
        dim_date.date,
        dim_date.is_week_last_day_or_now::boolean as is_week_last_day_or_now,
        dim_date.is_month_last_day_or_now::boolean as is_month_last_day_or_now,
        dim_date.is_quarter_last_day_or_now::boolean as is_quarter_last_day_or_now,
        dim_date.is_year_last_day_or_now::boolean as is_year_last_day_or_now,
        datediff(day, overdue_invoices.modified_due_date, dim_date.date) as overdue_days_cnt,
        case
            when overdue_days_cnt < 5 then '0 Stage [0-4] (No Action)'
            when overdue_days_cnt <= 11 then '1 Stage [5-11] (CS Team)'
            when overdue_days_cnt <= 24 then '2 Stage [12-24] (CC Team)'
            when overdue_days_cnt > 24 then '3 Stage [25+] (Legal Team)'
        end as collection_stages,
        case
            when overdue_days_cnt < 5 then '0. No Action'
            when
                overdue_days_cnt <= 8
                then '1. CS Team: The responsible CSM will reach out to the customer in the normal communication method they use'
            when overdue_days_cnt <= 11 then '2. CS Team: The responsible CSM team will call the customer offices to ensure the payment will happen.'
            when
                overdue_days_cnt <= 19
                then
                    '3. CS Team & CC Team: The responsible CSM team will call the customer offices to ensure the payment will happen. '
                    || 'Credit control team will call the customer again to make sure the message was delivered.'
            when overdue_days_cnt <= 24 then '4. CC Team: Demand Letter'
            when overdue_days_cnt <= 28 then '5. Legal Team: Call the Customer'
            when overdue_days_cnt > 28 then '6. Legal Team: Post Legal Letter'
        end as collection_actions,
        case
            when overdue_days_cnt = 0 then '2. On due date'
            when overdue_days_cnt <= 10 then '3. 1-10'
            when overdue_days_cnt <= 20 then '4. 11-20'
            when overdue_days_cnt <= 30 then '5. 21-30'
            when overdue_days_cnt <= 60 then '6. 31-60'
            when overdue_days_cnt <= 90 then '7. 61-90'
            when overdue_days_cnt <= 120 then '8. 91-120'
            when overdue_days_cnt > 120 then '9. 121+'
        end as overdue_days_bucket,
        overdue_invoices.*
    from {{ ref('int_date') }} as dim_date
        left join overdue_invoices
            on
                dim_date.date > overdue_invoices.modified_due_date
                and dim_date.date <= overdue_invoices.paid_or_current_date
    -- 2019-12-13 date is the date of the first overdue invoice, so using we just remove all dates with no overdue invoices before
    where dim_date.date >= '2019-12-13' and dim_date.date <= current_date()
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'date']) }} as primary_key,
        invoice_id,
        organization_id,
        shield_agreement_datum_id,

        -- Strings
        invoice_status,
        product_category,
        invoice_category,
        contract_type,
        invoice_type,
        organization_name,
        screening_status,
        admin_org_link,
        csm,
        netx_type,
        admin_invoice_dash_link,
        payment_method_type_group,
        collection_stages,
        collection_actions,
        overdue_days_bucket,

        -- Numerics
        current_overdue_days_cnt,
        overdue_days_cnt,
        amount_usd,
        credit_score_probability,

        -- Booleans
        is_contractor_payout_blocked,
        is_deposit_refund_blocked,
        is_week_last_day_or_now,
        is_month_last_day_or_now,
        is_quarter_last_day_or_now,
        is_year_last_day_or_now,
        date = current_date as is_current_state,
        has_entities_w_gp_early_payouts_allowed,
        has_entities_w_gp_notifications_enabled,
        has_entities_w_eor_early_payouts_allowed,
        has_entities_w_eor_notifications_enabled,
        has_blocked_withdrawals_from_balance,
        is_written_off,

        -- Dates
        date,
        paid_or_current_date,
        modified_due_date,

        -- Timestamps
        issued_at

        -- Semi-structured data
    from overdue_invoices_history
)

select * from final
