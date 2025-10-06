--rev_eor_revenues_service_report.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- Mobility Hourly Report Types
{% set immigration_fee_types = ('mobility_immigration_work_permit',
    'mobility_immigration_fast_track', 'mobility_immigration_employer_transfer', 'mobility_immigration_renewal_extension',
    'mobility_immigration_nomad_visa', 'mobility_immigration_dependant', 'mobility_immigration_dependant_renewal',
    'mobility_immigration_package', 'mobility_immigration_visa_cancellation', 'mobility_business_visa_travel_letter',
    'mobility_business_visa_document_preparation', 'mobility_business_visa_issuance', 'mobility_immigration_consultation', 'mobility_immigration_processing_fee')
    %}

{% set documentation_fee_types = ('mobility_document_preparation', 'mobility_document_management',
    'mobility_notification_general', 'mobility_notification_change_of_employer', 'mobility_notification_prefecture_notification',
    'mobility_document_issuance', 'mobility_document_collection', 'mobility_document_a1_certificate', 'mobility_document_review')
    %}

{% set standalone_fee_type = ('mobility_standalone_general')
    %}

{% set expense_fee_types = ('mobility_expense_government_fees', 'mobility_expense_mail_transportation',
    'mobility_expense_printing', 'mobility_expense_translation', 'mobility_expense_other')
    %}

-- 9
with platform_fees as (
    select
        service_report_id,
        fee_type,
        sum(amount) as amount
    from {{ ref('stg_deel_public__platform_fees') }}
    where
        fee_type in ('EOR_MONTHLY_FEE', 'MOBILITY_FEE')
        and service_report_id is not null
    group by all
),

invoice_billing as (
    select
        invoice_oid,
        eor_monthly_fee,
        mobility_monthly_fee
    from {{ ref('stg_deel_billing__fee_billing_invoices') }}
),

conversion_for_pricing_amount as (
    select
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where conversion_date::date = current_date - interval '1 day'
),

eor_invoices as (
    select
        sr.servicereports_id as report_id,
        inv.invoice_id,
        inv.invoice_oid,
        sr.contract_id,
        c.contract_oid,
        inv.status,
        inv.amount as invoice_amount,
        inv.currency as invoice_currency,
        inv.transaction_id,
        coalesce(i.issued_at, inv.issued_at, inv.created_at) as invoice_issued_at,
        coalesce(i.paid_at, inv.paid_at) as invoice_paid_at,
        inv.created_at as invoice_created_at,
        object_construct('invoiceId', inv.invoice_id, 'status', inv.status, 'reactivatedInvoiceId', inv.reactivated_invoice_id) as payload,
        inv.currency as contract_currency,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        eor.country as eor_country,
        eor_c.exclusivity_end,
        iff(eor_c.exclusivity_end > coalesce(i.issued_at, inv.issued_at, inv.created_at), 'free', eor.eor_type) as eor_type,
        es.employee_legal_name,
        es.employee_email,
        eor.eor_email,
        eor.eor_name,
        erev.eor_management_commission,
        eor.original_eor_management_commission,
        eor_c.has_work_visa,
        coalesce(es.eor_management_fee, es.management_fee) as mgmt_fee_from_eor_sow,
        round(
            coalesce(
                es.eor_management_fee_usd, es.management_fee_usd, iff(c.currency ilike 'USD%', es.management_fee, es.management_fee / cfpa.fx_rate)
            )
        ) as management_fee_usd,

        inv.currency_rates,
        iff(
            inv.currency_rates['rates'][inv.currency] is null
            and inv.currency like 'USD%', 1,
            inv.currency_rates['rates'][inv.currency]::numeric(38, 8)
        ) as rate,
        cfia.fx_rate as forex_fx_rate,
        inv.currency_rates['risks'][inv.currency]::numeric(38, 8) as fx_risks,
        inv.currency_rates['risk']::numeric(38, 8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as fx_rate_from_invoice,
        coalesce(mobility_pf.amount, ib.mobility_monthly_fee / fx_rate_from_invoice, 0) as mobility_management_fee_usd,
        boolor_agg(sr.type in ('eor_management_fee', 'eor_one_off_management_fee') or (sr.type in ('other', 'additional_fee') and lower(sr.description) in ('extra management fee for local payment', 'management fee'))) as has_management_line_item, -- boolean field to flag if invoice has line items related to mgmt fee. this is to avoid importing $0 records when there is no mgmt related line item.
        boolor_agg(
            sr.type = 'local_collection_fee'
            and lower(sr.description) in ('local payment service')
        ) as has_local_collection_line_item,
        sum(
        --previously than Feb25, we needed to rely on platform fees and invoice billing CTEs to capture the eor management fee correctly
        --once they were merged with mobility monthly fees. Starting on Feb25, the split was made directly on service reports, so then
        --we can use the service report amount once we have no results on platform fees and invoice billing CTEs
            case
                when
                    sr.type = 'eor_management_fee'
                    and date_trunc('month', invoice_issued_at) < '2025-02-01' then coalesce(eor_pf.amount, ib.eor_monthly_fee)
                when
                    sr.type = 'eor_management_fee'
                    and date_trunc('month', invoice_issued_at) >= '2025-02-01'
                    then coalesce(eor_pf.amount, ib.eor_monthly_fee, sr.amount)
                else 0
            end
        )
        + sum(
            iff(
                sr.type in ('other', 'additional_fee')
                and lower(sr.description) in ('extra management fee for local payment', 'management fee'),
                sr.amount, 0
            )
        )
        + sum(iff(
            sr.type = 'eor_one_off_management_fee', sr.amount, 0
        ))
            as management_fee, -- DR-2140, DR-4426 off cycle revenues generating data in a dedicated revenue column
        0 as adjustments,
        sum(
            iff(
                sr.type in {{ immigration_fee_types }}, sr.amount, 0
            )
        ) as immigration_fees,
        sum(
            iff(sr.type in {{ expense_fee_types }}, sr.amount, 0
            )
        ) as expense_fees,
        sum(
            iff(
                sr.type in {{ documentation_fee_types }}, sr.amount, 0
            )
        ) as documentation_fees,
        -- sum(iff(sr.type = {{ standalone_fee_type }}, sr.amount, 0)) as standalone_fees,
        sum(
            iff(
                sr.type = 'local_collection_fee', sr.amount, 0
            )
        ) as local_collection_fee,
        sum(
            iff(
                sr.type = 'off_boarding_fee', sr.amount, 0
            )
        ) as off_boarding_fee,
        sum(
            iff(
                sr.type = 'anytime_payroll_fee', sr.amount, 0
            )
        ) as anytime_payroll_fee,
        sum(case
            when
                sr.type = 'setup_fee'
                and date_trunc('month', invoice_issued_at) >= '2023-08-01' then sr.amount ---- dynamic calculation only from 1st of Aug'23 - Executive decision
            else 0
        end) as setup_fee,
        sum(
            iff(
                sr.type in ('wet_ink_fee', 'qes_fee'), sr.amount, 0
            )
        ) as wet_ink_fee,
        sum(
            iff(
                sr.type = 'foreign_currency_fee', sr.amount, 0
            )
        ) as foreign_currency_contract_fee,
        sum(
            iff(
                sr.type = 'eor_mass_termination_fee', sr.amount, 0
            )
        ) as eor_mass_termination_fee,
        sum(
            iff(
                sr.type = 'meal_voucher_fee', sr.amount, 0
            )
        ) as eor_meal_voucher_fee,
        sum(
            iff(
                sr.type = 'mental_health_fee', sr.amount, 0
            )
        ) as mental_health_fee,
        sum(
            iff(
                sr.type = 'fertility_fee', sr.amount, 0
            )
        ) as fertility_fee


    from
        {{ ref('stg_deel_public__invoice') }} as inv
        left join {{ ref('stg_deel_public__service_reports') }} as sr
            on inv.invoice_id = sr.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on
                sr.contract_id = c.contract_id
                and c.contract_type in ('eor', null) -- eor mass termination and finance late fees will have null contract_ids
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_c
            on c.contract_id = eor_c.contract_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as es
            on
                eor_c.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join {{ ref('int_eor_management_commissions') }} as erev
            on eor_c.eor_contract_id = erev.eor_contract_id
        left join conversion_for_pricing_amount as cfpa
            on c.currency = cfpa.to_currency
        left join conversion_for_pricing_amount as cfia
            on inv.currency = cfia.to_currency
        left join {{ ref('int_eors') }} as eor
            on eor_c.eor_id = eor.eor_id
        left join platform_fees as eor_pf
            on
                sr.servicereports_id = eor_pf.service_report_id
                and eor_pf.fee_type = 'EOR_MONTHLY_FEE'
        left join platform_fees as mobility_pf
            on
                sr.servicereports_id = mobility_pf.service_report_id
                and mobility_pf.fee_type = 'MOBILITY_FEE'

        left join {{ ref('stg_deel_public__invoice') }} as i
            on
                inv.invoice_id = i.reactivated_invoice_id
                and i.invoice_id != 2022772    -- TODO: #806 Remove this filter -> https://letsdeel.slack.com/archives/C67KH2S7J/p1642081082347700
        left join invoice_billing as ib
            on inv.invoice_oid = ib.invoice_oid
    where
        inv.contract_id in (-233, -234, -235, -253)
        and inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and inv.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')

    group by all
),

eor_comission as (
    select
        e.report_id,
        e.transaction_id,
        e.invoice_id,
        e.invoice_oid,
        e.invoice_amount,
        e.invoice_currency,
        e.invoice_created_at,
        e.contract_id,
        e.contract_oid,
        e.status as invoice_status,
        e.contract_currency,
        e.invoice_issued_at::date as invoice_issued_at,
        e.invoice_paid_at::date as invoice_paid_at,
        e.profile_id,
        e.team_id,
        e.organization_id,
        e.eor_country,
        e.eor_type,
        e.employee_legal_name,
        e.employee_email,
        e.eor_email,
        e.eor_name,
        e.fx_rate_from_invoice,
        1 as fx_rate,
        e.forex_fx_rate,
        e.has_management_line_item,
        e.has_local_collection_line_item,
        coalesce(e.management_fee, 0) as management_fee,
        coalesce(div0null(e.management_fee, coalesce(e.fx_rate_from_invoice, e.forex_fx_rate)), 0) as management_fee_usd,
        coalesce(e.mobility_management_fee_usd, 0) as mobility_management_fee_usd,
        coalesce(e.immigration_fees, 0) as imm_fees_usd,
        coalesce(e.expense_fees, 0) as expense_fees_usd,
        coalesce(e.documentation_fees, 0) as documentation_fee_usd,
        coalesce(e.adjustments, 0) as adjustments,
        coalesce(e.adjustments, 0) as adjustments_usd,
        coalesce(e.local_collection_fee, 0) as local_collection_fee,
        coalesce(div0null(e.local_collection_fee, coalesce(e.fx_rate_from_invoice, e.forex_fx_rate)), 0) as local_collection_fee_usd,
        coalesce(e.off_boarding_fee, 0) as off_boarding_fee,
        coalesce(div0null(e.off_boarding_fee, coalesce(e.fx_rate_from_invoice, e.forex_fx_rate)), 0) as off_boarding_fee_usd,
        coalesce(e.anytime_payroll_fee, 0) as anytime_payroll_fee,
        coalesce(div0null(e.anytime_payroll_fee, coalesce(e.fx_rate_from_invoice, e.forex_fx_rate)), 0) as anytime_payroll_fee_usd,
        coalesce(e.setup_fee, 0) as setup_fee,
        coalesce(div0null(e.setup_fee, coalesce(e.fx_rate_from_invoice, e.forex_fx_rate)), 0) as setup_fee_usd,
        coalesce(e.wet_ink_fee, 0) as wet_ink_fee,
        coalesce(div0null(e.wet_ink_fee, coalesce(e.fx_rate_from_invoice, e.forex_fx_rate)), 0) as wet_ink_fee_usd,
        coalesce(e.foreign_currency_contract_fee, 0) as foreign_currency_contract_fee,
        coalesce(div0null(e.foreign_currency_contract_fee, coalesce(e.fx_rate_from_invoice, e.forex_fx_rate)), 0)
            as foreign_currency_contract_fee_usd,
        coalesce(e.eor_mass_termination_fee, 0) as eor_mass_termination_fee,
        coalesce(div0null(e.eor_mass_termination_fee, coalesce(e.fx_rate_from_invoice, e.forex_fx_rate)), 0) as eor_mass_termination_fee_usd,
        coalesce(e.eor_meal_voucher_fee, 0) as eor_meal_voucher_fee,
        coalesce(div0null(e.eor_meal_voucher_fee, coalesce(e.fx_rate_from_invoice, e.forex_fx_rate)), 0) as eor_meal_voucher_fee_usd,
        coalesce(e.mental_health_fee, 0) as mental_health_fee,
        coalesce(div0null(e.mental_health_fee, coalesce(e.fx_rate_from_invoice, e.forex_fx_rate)), 0) as mental_health_fee_usd,
        coalesce(e.fertility_fee, 0) as fertility_fee,
        coalesce(div0null(e.fertility_fee, coalesce(e.fx_rate_from_invoice, e.forex_fx_rate)), 0) as fertility_fee_usd,
        e.original_eor_management_commission,
        e.has_work_visa,
        e.mgmt_fee_from_eor_sow,
        case
            when e.eor_type = 'free' then 0
            when e.eor_name in ('Yves Pierre Leroy', 'Yves Leroy') then 0.25 -- DR-2450
            when e.eor_name = 'Credit Control' then 0.2 -- DR-3675
            when e.eor_name = 'Adam Craighill' then 0.2 -- DR-3675
            -- GO GLOBAL commission logic
            when split_part(e.eor_email, '@', 2) = 'goglobalgeo.com'
                then
                    case
                        when e.contract_currency = 'USD' and e.management_fee < 750 then 0.05
                        when e.contract_currency = 'USD' and e.management_fee >= 750 and invoice_issued_at < '2021-02-01' then 0.10
                        when e.contract_currency = 'USD' and e.management_fee >= 750 and invoice_issued_at >= '2021-02-01' then 0.18

                        when e.contract_currency = 'EUR' and e.management_fee < 600 then 0.05
                        when e.contract_currency = 'EUR' and e.management_fee >= 600 and invoice_issued_at < '2021-02-01' then 0.10
                        when e.contract_currency = 'EUR' and e.management_fee >= 600 and invoice_issued_at >= '2021-02-01' then 0.18

                        when management_fee_usd < 750 then 0.05
                        when management_fee_usd >= 750 and invoice_issued_at < '2021-02-01' then 0.10
                        when management_fee_usd >= 750 and invoice_issued_at >= '2021-02-01' then 0.18
                    end
            else e.eor_management_commission
        end as eor_management_commission
    from
        eor_invoices as e
)

select
    {{ dbt_utils.generate_surrogate_key(['invoice_id', 'report_id', 'contract_id']) }} as unique_key,
    report_id,
    transaction_id,
    invoice_id,
    invoice_oid,
    invoice_amount,
    invoice_currency,
    contract_id,
    contract_oid,
    invoice_status,
    invoice_issued_at,
    invoice_paid_at,
    profile_id,
    team_id,
    organization_id,
    contract_currency,
    eor_country,
    eor_type,
    employee_legal_name,
    employee_email,
    eor_email,
    eor_name,
    fx_rate_from_invoice,
    fx_rate,
    forex_fx_rate,
    has_management_line_item,
    has_local_collection_line_item,
    management_fee_usd,
    eor_management_commission,
    original_eor_management_commission,
    has_work_visa,
    mgmt_fee_from_eor_sow,
    adjustments_usd,
    mobility_management_fee_usd,
    -- old fields that Elijah removed from model (DR-7189)
    --iff(has_work_visa and mgmt_fee_from_eor_sow = 899 and management_fee_usd > 300, 300 * fx_rate, 0) as mobility_management_fee_old,
    --iff(has_work_visa and mgmt_fee_from_eor_sow = 899 and management_fee_usd > 300, 300, 0) as mobility_management_fee_usd_old,
    imm_fees_usd + mobility_management_fee_usd as immigration_fees_usd,
    imm_fees_usd as immigration_fees_usd_split,
    expense_fees_usd,
    documentation_fee_usd,
    immigration_fees_usd + expense_fees_usd + documentation_fee_usd as mobility_revenue_usd,
    -- standalone_fees,
    -- standalone_fees_usd,
    -- revenue stream id 56
    local_collection_fee,
    local_collection_fee_usd,

    -- revenue stream id 57
    off_boarding_fee,
    off_boarding_fee_usd,

    -- revenue stream id 58
    anytime_payroll_fee,
    anytime_payroll_fee_usd,

    -- revenue stream id 59
    setup_fee,
    setup_fee_usd,

    -- revenue stream id 60
    wet_ink_fee,
    wet_ink_fee_usd,

    -- revenue stream id 62
    foreign_currency_contract_fee,
    foreign_currency_contract_fee_usd,

    -- revenue stream id 75
    eor_mass_termination_fee,
    eor_mass_termination_fee_usd,

    --revenue stream id 132
    eor_meal_voucher_fee,
    eor_meal_voucher_fee_usd,

    --revenue stream 140
    mental_health_fee,
    mental_health_fee_usd,

    --revenue_stream 141
    fertility_fee,
    fertility_fee_usd,

    -- revenue stream id 9
    management_fee * eor_management_commission + adjustments
    - iff(has_work_visa and mgmt_fee_from_eor_sow = 899 and management_fee_usd > 300, 300, 0) as amount_lc,
    management_fee_usd * eor_management_commission + adjustments_usd
    - iff(has_work_visa and mgmt_fee_from_eor_sow = 899 and management_fee_usd > 300, 300, 0) as amount_usd
from
    eor_comission

order by 2
