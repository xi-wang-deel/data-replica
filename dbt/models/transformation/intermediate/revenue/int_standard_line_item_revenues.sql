--int_standard_line_item_revenues.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly']
) }}

{% set standard_recognition_without_open_invoices = ('payroll_year_end_closing', 'payroll_parallel_run_fee', 'payroll_onboarding_offboarding',
    'payroll_new_report_and_modifications', 'payroll_funding', 'payroll_entity_setup_fee', 'payroll_add-ons', 'gp_software_fee', 'gp_employee_service_fee',
    'global_payroll_monthly_fee', 'benefits_premium_markup', 'benefits_premium_employer_contribution', 'gp_software_fee'
    'gp_payroll_fee_per_country', 'gp_employee_service_fee', 'deel_shield_monthly_fee', 'gp_gl_custom_configuration')
    %}
--all global payroll + benefits contribution revenue streams

{% set payment_recognition = ('contractor_monthly_fee', 'contractor_monthly_variable_fee', 'premium_monthly_fee',
    'background_checks')
    %}
--ic + background revenue streams

with reports as (
    select * from {{ ref('int_revenue_reports') }}
),

line_item_revenue_mapping as (
    select * from {{ ref('line_item_revenue_mapping') }} where line_item_revenue_source in ('standard')
),

line_item as (
    select * from {{ ref('stg_deel_public__invoice_line_item') }} where deleted_at is null
),

child_invoices as (
    select * from {{ ref('int_child_invoices') }}
),

gp_invoice_inputs as (
    select
        invoice_id as invoice_oid,
        min(cycle_start_date) as inv_cycle_start_date,
        max(cycle_end_date) as inv_cycle_end_date
    from {{ ref('stg_deel_public__gp_invoice_inputs') }}
    group by 1
),

final as (
    select
    -- IDs
        li.line_item_id,
        li.invoice_id,
        --if it's shield, bring the shield_source_contract_id once by standard the invoice is charged on shield msa
        --if not, bring the contract id from reports or the contract id from child invoice if it's not a negative contract id
        iff(mp.revenue_stream_id = 5, rp.shield_source_contract_id, coalesce(rp.contract_id, iff(ci.contract_id > 0, ci.contract_id, null)))
            as contract_id,
        ci.organization_id,
        mp.revenue_stream_id,

        -- Strings
        li.type as line_item_type,
        li.description,
        ci.currency,
        ci.status as invoice_status,

        -- Dates
        --Determining the different recognition dates
        case
            when
                mp.revenue_stream_code in (
                    'deel_shield_monthly_fee',
                    'shield_unrealized_commitment_fee',
                    'contractor_unrealized_commitment_fee',
                    'eor_unrealized_commitment_fee',
                    'gp_unrealized_commitment_fee'
                )
                then coalesce(rp.service_period, ci.issued_at)::date
            when
                mp.revenue_stream_code = 'payroll_add-ons'
                then coalesce(li.date_service_start, rp.service_period, ci.issued_at)::date
            else coalesce(gpi.inv_cycle_end_date, ci.issued_at)::date
        end as revenue_date,
        case
            when
                mp.revenue_stream_code in (
                    'deel_shield_monthly_fee',
                    'shield_unrealized_commitment_fee',
                    'contractor_unrealized_commitment_fee',
                    'eor_unrealized_commitment_fee',
                    'gp_unrealized_commitment_fee'
                )
                then coalesce(rp.service_period, ci.issued_at)
            else coalesce(gpi.inv_cycle_end_date, ci.issued_at)
        end as revenue_date_ts,
        ci.paid_at::date as sales_revenue_date,
        --Booleans
        --Determining the different recognition types separating them by blocks
        case
            when
                mp.revenue_stream_code in {{ payment_recognition }}
                and ci.status in ('processing', 'paid') and ci.paid_at is not null then true
            when
                mp.revenue_stream_code in {{ standard_recognition_without_open_invoices }}
                and ci.status in ('pending', 'processing', 'paid') then true
            when
                mp.revenue_stream_code not in {{ payment_recognition }}
                and mp.revenue_stream_code not in {{ standard_recognition_without_open_invoices }}
                and ci.status in ('open', 'pending', 'processing', 'paid', 'credited', 'refunded') then true
            else false
        end as is_revenue_recognizable,

        --Numbers
        ci.conversion_rate,
        --to-do: this was a isolated fix regarding invoice 34461230 issued wrong for PEO to unblock the sales comp process
        --the long term fix will be made in early september once the introduction of partial refunds impacts other streams
        iff(mp.revenue_stream_id = 73, li.total - li.amount_refunded, li.total) as amount_in_local_currency,
        div0null(amount_in_local_currency, ci.conversion_rate) as revenue_in_usd

    from line_item as li
        left join child_invoices as ci
            on li.invoice_id = ci.invoice_id
        left join line_item_revenue_mapping as mp
            on li.type = mp.line_item_type
        left join gp_invoice_inputs as gpi
            on ci.invoice_oid = gpi.invoice_oid
        left join reports as rp
            on li.report_id = rp.public_id
    where
        is_revenue_recognizable = true
        and ci.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')
        and revenue_date < current_date()
        -- prepaid_billing_expired_credits we only want positive values to match fact_revenues
        and (
            ci.type != 'PREPAID_BILLING_EXPIRED_CREDITS'
            or (ci.type = 'PREPAID_BILLING_EXPIRED_CREDITS' and li.total > 0)
        )
        --EOR_NON_STATUTORY_EMPLOYER_COST should be recognized just when mentions the safety training
        and (
            (
                li.type in ('EOR_NON_STATUTORY_EMPLOYER_COST', 'EOR_HEALTH_AND_SAFETY_TRAINING_COST')
                and (li.description ilike '%Safety Training%' or li.description ilike '%Health and Safety Training%')
                or li.description ilike 'Non Statutory Employer Contributions: Contribution to Jan-Aug 2025%'
            )
            or li.type not in ('EOR_NON_STATUTORY_EMPLOYER_COST', 'EOR_HEALTH_AND_SAFETY_TRAINING_COST')
        )
    group by all
)

select
    {{ dbt_utils.generate_surrogate_key(['line_item_id', 'invoice_id', 'revenue_stream_id']) }} as unique_key,
    *
from final
