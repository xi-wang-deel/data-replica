-- int_fintech_child_invoices

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['bi_daily']
  )
}}

with base_revenue as ( -- child invoice IC and EOR revenue
    select
        invoice_id,
        sum(iff(revenue_stream_id = 28, revenue_in_local_currency, 0)) as contractor_saas_fees_revenue_lc,
        sum(iff(revenue_stream_id = 28, revenue_in_usd, 0)) as contractor_saas_fees_revenue_usd,
        sum(iff(revenue_stream_id = 29, revenue_in_local_currency, 0)) as contractor_service_fees_revenue_lc,
        sum(iff(revenue_stream_id = 29, revenue_in_usd, 0)) as contractor_service_fees_revenue_usd,
        sum(iff(revenue_category = 'Contractor fees', revenue_in_local_currency, 0)) as total_contractor_fees_revenue_lc,
        sum(iff(revenue_category = 'Contractor fees', revenue_in_usd, 0)) as total_contractor_fees_revenue_usd,
        sum(iff(revenue_stream_id = 9, revenue_in_local_currency, 0)) as eor_management_fee_lc,
        sum(iff(revenue_stream_id = 9, revenue_in_usd, 0)) as eor_management_fee_usd,
        sum(iff(revenue_category = 'EOR', revenue_in_local_currency, 0)) - eor_management_fee_lc as other_eor_revenue_lc,
        sum(iff(revenue_category = 'EOR', revenue_in_usd, 0)) - eor_management_fee_usd as other_eor_revenue_usd,
        sum(iff(revenue_stream_id = 38, revenue_in_local_currency, 0)) as eor_immigration_services_lc,
        sum(iff(revenue_stream_id = 38, revenue_in_usd, 0)) as eor_immigration_services_usd,
        sum(iff(revenue_category = 'Global payroll', revenue_in_local_currency, 0)) as total_gp_revenue_lc,
        sum(iff(revenue_category = 'Global payroll', revenue_in_usd, 0)) as total_gp_revenue_usd,
        sum(revenue_in_local_currency) as total_revenue_lc,
        sum(revenue_in_usd) as total_revenue_usd

    from {{ ref('fact_revenues_base') }}
    where
        revenue_category in ('EOR', 'Contractor fees', 'EOR immigration fees')
        and invoice_id is not null
    group by all
),

shield_revenue as ( --shield revenue from the msa invoice
    select
        contract_id,
        invoice_id,
        sum(iff(revenue_stream_id = 5, revenue_in_local_currency, 0)) as deel_shield_fee_lc,
        sum(iff(revenue_stream_id = 5, revenue_in_usd, 0)) as deel_shield_fee_usd
    from {{ ref('fact_revenues_base') }}
    where
        revenue_stream_id in (5)
    group by all
),

base_hourly_report as ( -- invoice amount detail using invoice hourly report. This CTE categorize the most relevant hourly report type
    select
        invoice_id,
        type,
        total,
        total_usd,
        coalesce(type in (
            'management_fee', 'gp_payroll_employee_fee', 'gp_payroll_funding_fee', 'gp_payroll_onboarding_fee',
            'gp_offcycle_modifications_or_rerun_fee', 'gp_payroll_offboarding_fee', 'gp_add_on_fee',
            'gp_payroll_entity_setup_fee', 'gp_parallel_run_fee', 'foreign_currency_contract_fee',
            'anytime_payroll_fee'
        ), false) as is_revenue,
        coalesce(type in ('gp_employee_funding', 'us_payroll_employee_funding', 'peo_employee_funding', 'eor_funding_statement'), false)
            as is_employee_funding,
        coalesce(type in ('work'), false) as is_salary,
        coalesce(type in ('employer_cost', 'pension', 'signing_bonus_employer_cost'), false) as is_employer_cost,
        coalesce(type in ('gp_deposit', 'deposit'), false) as is_deposit
    from {{ ref('int_hourly_report') }}
),

base_hourly_report_type_breakdown as ( -- aggregating per child invoice id the hourly report types
    select
        invoice_id,
        sum(iff(is_revenue, total, 0)) as revenue_lc,
        sum(iff(is_revenue, total_usd, 0)) as revenue_usd,
        sum(iff(is_employee_funding, total, 0)) as employee_funding_lc,
        sum(iff(is_employee_funding, total_usd, 0)) as employee_funding_usd,
        sum(iff(is_salary, total, 0)) as salary_lc,
        sum(iff(is_salary, total_usd, 0)) as salary_usd,
        sum(iff(is_employer_cost, total, 0)) as employer_cost_lc,
        sum(iff(is_employer_cost, total_usd, 0)) as employer_cost_usd,
        sum(iff(is_deposit, total, 0)) as deposit_lc,
        sum(iff(is_deposit, total_usd, 0)) as deposit_usd,
        sum(
            iff(
                is_revenue = false
                and is_employee_funding = false
                and is_salary = false
                and is_employer_cost = false
                and is_deposit = false,
                total,
                0
            )
        ) as others_lc,
        sum(
            iff(
                is_revenue = false
                and is_employee_funding = false
                and is_salary = false
                and is_employer_cost = false
                and is_deposit = false,
                total_usd,
                0
            )
        ) as others_usd,
        sum(total) as total_amount_lc,
        sum(total_usd) as total_amount_usd

    from base_hourly_report
    group by all
),

base_parent as ( -- select only paid parent invoices. This will be inner joined in the final CTE to keep only child invoices with paid parents
    select invoice_id
    from {{ ref('base_invoices') }}
    where
        is_parent_invoice = true
        and status in ('paid', 'processing')
),

base_shield as ( -- link the shield internal and msa child invoices in one line. In the final cte the msa invoice will be removed
    select
        i.invoice_id,
        i.parent_invoice_id,
        fi.invoice_id as shield_child_invoice_id,
        fi.parent_invoice_id as shield_parent_invoice_id,
        fi.contract_id as shield_contract_id,
        fi.amount as shield_amount,
        fi.amount_usd as shield_amount_usd,
        fi.payment_method as shield_payment_method

    from {{ ref('base_invoices') }} as i --child internal invoice
        left join {{ ref('base_invoices') }} as p --parent internal invoice
            on i.parent_invoice_id = p.invoice_id
        left join {{ ref('base_invoices') }} as fi --msa invoice
            on p.shield_msa_invoice_id = fi.invoice_id
    where
        i.is_parent_invoice = false
        and i.payment_method = 'internal'
),

base_contracts as ( -- product per contract
    select
        contract_id,
        contract_type_main,
        case
            when contract_type in ('eor', 'eor_management_fee', 'eor_one_off_management_fee') then 'eor'
            when contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_milestones', 'payg_tasks') then 'ic'
            when contract_type in ('gp_client_agreement', 'global_payroll') then 'gp'
            else 'others'
        end as contract_aggregation --definition from revenue dashboard
    from {{ ref('int_contracts') }}
    group by all
),

base_invoices as ( --select child invoices
    select
        i.invoice_id,
        i.contract_id,
        i.contractor_profile_id,
        i.organization_id,
        i.parent_invoice_id,
        i.contractor_tx_id,
        i.status,
        i.currency,
        i.payment_currency,
        i.payment_method,
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.exchange_fees,
        i.fx_rate,
        i.fx_rate_payment,
        i.adjustment as adjustment_vat,
        i.issued_at,
        i.paid_at,
        i.type,
        bc.contract_aggregation,
        h.revenue_lc = h.total_amount_lc as is_fee_invoice,
        coalesce(h.revenue_lc, 0) as revenue_lc,
        coalesce(h.revenue_usd, 0) as revenue_usd,
        coalesce(h.employee_funding_lc, 0) as employee_funding_lc,
        coalesce(h.employee_funding_usd, 0) as employee_funding_usd,
        coalesce(h.salary_lc, 0) as salary_lc,
        coalesce(h.salary_usd, 0) as salary_usd,
        coalesce(h.employer_cost_lc, 0) as employer_cost_lc,
        coalesce(h.employer_cost_usd, 0) as employer_cost_usd,
        coalesce(h.deposit_lc, 0) as deposit_lc,
        coalesce(h.deposit_usd, 0) as deposit_usd,
        coalesce(h.others_lc, 0) as others_lc,
        coalesce(h.others_usd, 0) as others_usd,
        coalesce(h.total_amount_lc, 0) as total_amount_lc,
        coalesce(h.total_amount_usd, 0) as total_amount_usd,
        coalesce(bc.contract_type_main = 'ic' and cb.transaction_id is not null, false) as is_contractor_balances_invoice

    from {{ ref('base_invoices') }} as i
        inner join base_parent as ibis
            on i.parent_invoice_id = ibis.invoice_id
        left join base_hourly_report_type_breakdown as h
            on i.invoice_id = h.invoice_id
        left join base_contracts as bc
            on i.contract_id = bc.contract_id
        left join {{ ref('int_transactions') }} as cb
            on
                i.contractor_tx_id = cb.transaction_id
                and cb.transaction_type = 'pay_in'
    where
        i.is_parent_invoice = false
        and i.status in ('paid', 'cancelled', 'refunded', 'skipped', 'processing')
        and i.amount > 0 -- saas fees
),

base_tms as ( -- select tms provider per invoice
    select
        invoice_id,
        provider
    from {{ ref('int_reconciliation_invoices') }}
    -- filter only one provider per invoice.
    -- it's prioritizing the most recent INCOMING transaction
    qualify
        row_number() over (partition by invoice_id order by direction asc, transaction_created_at desc) = 1
),

final as (
    select
        -- IDs
        i.invoice_id,
        i.contract_id,
        i.contractor_profile_id,
        i.organization_id,
        i.parent_invoice_id,
        coalesce(sd.shield_parent_invoice_id, i.parent_invoice_id) as adjusted_shield_parent_invoice_id, --adjusted parent invoice_id for shield invoices
        i.contractor_tx_id,
        sd.shield_child_invoice_id,
        sd.shield_parent_invoice_id,
        sd.shield_contract_id,
        -- Strings
        i.status,
        i.currency,
        i.payment_currency,
        i.payment_method,
        i.type,
        sd.shield_payment_method,
        tms.provider,
        i.contract_aggregation,
        -- Numerics
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.exchange_fees,
        i.fx_rate,
        i.fx_rate_payment,
        i.adjustment_vat,
        coalesce(sd.shield_amount, 0) as shield_amount,
        coalesce(sd.shield_amount_usd, 0) as shield_amount_usd,

        i.employee_funding_lc,
        i.employee_funding_usd,
        i.salary_lc,
        i.salary_usd,
        i.employer_cost_lc,
        i.employer_cost_usd,
        i.deposit_lc,
        i.deposit_usd,
        i.others_lc,
        i.others_usd,

        coalesce(sf.deel_shield_fee_lc / count(*) over (partition by sd.shield_child_invoice_id, i.contract_id), 0) as deel_shield_fee_lc,
        coalesce(sf.deel_shield_fee_usd / count(*) over (partition by sd.shield_child_invoice_id, i.contract_id), 0) as deel_shield_fee_usd,
        coalesce(r.contractor_saas_fees_revenue_lc, 0) as contractor_saas_fees_revenue_lc,
        coalesce(r.contractor_saas_fees_revenue_usd, 0) as contractor_saas_fees_revenue_usd,
        coalesce(r.contractor_service_fees_revenue_lc, 0) as contractor_service_fees_revenue_lc,
        coalesce(r.contractor_service_fees_revenue_usd, 0) as contractor_service_fees_revenue_usd,
        coalesce(r.eor_management_fee_lc, 0) as eor_management_fee_lc,
        coalesce(r.eor_management_fee_usd, 0) as eor_management_fee_usd,
        coalesce(r.other_eor_revenue_lc, 0) as other_eor_revenue_lc,
        coalesce(r.other_eor_revenue_usd, 0) as other_eor_revenue_usd,
        coalesce(r.eor_immigration_services_lc, 0) as eor_immigration_services_lc,
        coalesce(r.eor_immigration_services_usd, 0) as eor_immigration_services_usd,
        coalesce(r.total_gp_revenue_lc, 0) as total_gp_revenue_lc,
        coalesce(r.total_gp_revenue_usd, 0) as total_gp_revenue_usd,
        case
            -- if it's a negative contract_id, invoice amount should be all revenue
            when i.contract_id < 0 then i.amount - r.total_revenue_lc
            when
                i.contract_aggregation = 'gp' and i.type = 'GP_FUNDING_STATEMENT'
                -- invoice_amount - (hourly report amount - hourly report revenue + dbt revenue)
                then i.amount - (coalesce(i.total_amount_lc, 0) - coalesce(i.revenue_lc, 0) + coalesce(r.total_gp_revenue_lc, 0))
            when i.contract_aggregation = 'gp' then i.amount - coalesce(r.total_gp_revenue_lc, 0)
            when
                i.contract_aggregation = 'eor'
                then
                    i.amount
                    - (coalesce(i.total_amount_lc, 0) - coalesce(i.revenue_lc, 0) + coalesce(r.eor_management_fee_lc + r.other_eor_revenue_lc, 0))
        end as amount_diff_lc,
        case
            -- if it's a negative contract_id, invoice amount should be all revenue
            when i.contract_id < 0 then i.amount_usd - r.total_revenue_usd
            when
                i.contract_aggregation = 'gp' and i.type = 'GP_FUNDING_STATEMENT'
                -- invoice_amount - (hourly report amount - hourly report revenue + dbt revenue)
                then i.amount_usd - (coalesce(i.total_amount_usd, 0) - coalesce(i.revenue_usd, 0) + coalesce(r.total_gp_revenue_usd, 0))
            when i.contract_aggregation = 'gp' then i.amount_usd - coalesce(r.total_gp_revenue_usd, 0)
            when
                i.contract_aggregation = 'eor'
                then
                    i.amount_usd
                    - (coalesce(i.total_amount_usd, 0) - coalesce(i.revenue_usd, 0) + coalesce(r.eor_management_fee_usd + r.other_eor_revenue_usd, 0))
        end as amount_diff_usd,
        -- Booleans
        iff(i.is_contractor_balances_invoice, true, abs(amount_diff_lc) < 1) as is_amount_lc_consistent,
        iff(i.is_contractor_balances_invoice, true, abs(amount_diff_usd) < 1) as is_amount_usd_consistent,
        i.is_contractor_balances_invoice,
        -- Dates
        -- Timestamps
        i.issued_at,
        i.paid_at
        -- Semi-structured data

    from
        base_invoices as i
        left join base_revenue as r
            on i.invoice_id = r.invoice_id
        left join base_shield as sd
            on i.invoice_id = sd.invoice_id
        /*remove the duplicate msa invoices*/
        left join base_shield as sd_remove
            on i.invoice_id = sd_remove.shield_child_invoice_id
        left join base_tms as tms
            on i.parent_invoice_id = tms.invoice_id
        left join shield_revenue as sf
            on
                sd.shield_child_invoice_id = sf.invoice_id
                and i.contract_id = sf.contract_id
    where
        sd_remove.shield_child_invoice_id is null
)

select *
from final
