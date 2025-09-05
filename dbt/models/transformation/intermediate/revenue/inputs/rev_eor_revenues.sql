-- rev_eor_revenues.sql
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
    'mobility_business_visa_document_preparation', 'mobility_business_visa_issuance', 'mobility_immigration_consultation')
    %}

{% set documentation_fee_types = ('mobility_document_preparation', 'mobility_document_management',
    'mobility_notification_general', 'mobility_notification_change_of_employer', 'mobility_notification_prefecture_notification',
    'mobility_document_issuance', 'mobility_document_collection', 'mobility_document_a1_certificate')
    %}

/* {% set standalone_fee_type = ('mobility_standalone_general')
    %} */

{% set expense_fee_types = ('mobility_expense_government_fees', 'mobility_expense_mail_transportation',
    'mobility_expense_printing', 'mobility_expense_translation', 'mobility_expense_other')
    %}

-- 9
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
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
        hr.hourly_report_id::number(38, 0) as report_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.contract_id,
        c.contract_oid,
        inv.status,
        inv.amount as invoice_amount,
        inv.currency as invoice_currency,
        inv.transaction_id,
        coalesce(pi.issued_at, inv.issued_at, inv.created_at) as invoice_issued_at,
        coalesce(pi.paid_at, inv.paid_at) as invoice_paid_at,
        object_construct('invoiceId', inv.invoice_id, 'status', inv.status, 'reactivatedInvoiceId', inv.reactivated_invoice_id) as payload,
        inv.currency as contract_currency,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        eor.country as eor_country,
        eor_c.exclusivity_end,
        iff(eor_c.exclusivity_end > coalesce(pi.issued_at, inv.issued_at, inv.created_at), 'free', eor.eor_type) as eor_type,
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
        ) as mgmt_fee_from_eor_sow_usd,
        coalesce(sub.management_fee_amount, 0) as mobility_management_fee,
        coalesce(sub.management_fee_amount_usd, 0) as mobility_management_fee_usd,
        inv.currency_rates,
        iff(
            inv.currency_rates['rates'][inv.currency] is null and inv.currency like 'USD%',
            1,
            inv.currency_rates['rates'][inv.currency]::numeric(38, 8)
        ) as rate,
        inv.currency_rates['risks'][inv.currency]::numeric(38, 8) as fx_risks,
        inv.currency_rates['risk']::numeric(38, 8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as fx_rate_from_invoice,
        boolor_agg(hr.type in ('management_fee', 'eor_one_off_management_fee') or (hr.type in ('other', 'additional_fee') and lower(hr.description) in ('extra management fee for local payment', 'management fee'))) as has_management_line_item, -- boolean field to flag if invoice has line items related to mgmt fee. this is to avoid importing $0 records when there is no mgmt related line item.
        boolor_agg(hr.type = 'local_collection_fee' and lower(hr.description) in ('local payment service')) as has_local_collection_line_item,
        sum(iff(hr.type in ('management_fee', 'eor_one_off_management_fee'), hr.total, 0))
        + sum(iff(hr.type in ('other', 'additional_fee') and lower(hr.description) in ('extra management fee for local payment', 'management fee'), hr.total, 0)) as original_management_fee, -- DR-2140, DR-4426 off cycle revenues generating data in a dedicated revenue column
        sum(coalesce(hr.deel_commission, 0)) as adjustments,
        sum(
            iff(
                hr.type not in ('expense', 'bonus', 'allowance')
                and lower(hr.description) like any ('%immigration%processing%fee%', '%immigration%business%letter%'),
                hr.total,
                0
            )
        )
        + sum(iff(
            hr.type = 'mobility_immigration_processing_fee'
            and lower(hr.description) like any ('%applicant%cost%', '%dependent%cost%'), hr.total, 0
        ))
        + sum(iff(hr.type in {{ immigration_fee_types }}, hr.total, 0)) as immigration_fees,
        sum(
            iff(
                hr.type not in ('expense', 'bonus', 'allowance')
                and lower(hr.description) like any ('%government%statutory%legal%', '%government%fee%'),
                hr.total,
                0
            )
        )
        + sum(iff(hr.type in {{ expense_fee_types }}, hr.total, 0)) as expense_fees,
        sum(iff(hr.type not in ('expense', 'bonus', 'allowance') and lower(hr.description) like any ('%documentation%fee%'), hr.total, 0))
        + sum(iff(hr.type in {{ documentation_fee_types }}, hr.total, 0)) as documentation_fees,
        -- sum(iff(hr.type = {{ standalone_fee_type }}, hr.total, 0)) as standalone_fees,
        sum(iff(hr.type = 'local_collection_fee', hr.total, 0)) as local_collection_fee,
        sum(iff(hr.type = 'off_boarding_fee', hr.total, 0)) as off_boarding_fee,
        sum(iff(hr.type = 'anytime_payroll_fee', hr.total, 0)) as anytime_payroll_fee,
        sum(case
            when
                hr.type = 'setup_fee'
                and date_trunc('month', invoice_issued_at) >= '2023-08-01' then hr.total ---- dynamic calculation only from 1st of Aug'23 - Executive decision
            else 0
        end) as setup_fee,
        sum(iff(hr.type = 'wet_ink_fee', hr.total, 0)) as wet_ink_fee,
        sum(iff(hr.type = 'foreign_currency_contract_fee', hr.total, 0)) as foreign_currency_contract_fee,
        sum(iff(hr.type = 'tax_ruling', hr.total, 0)) as tax_ruling_fee,
        sum(iff(hr.type = 'legal_fee', hr.total, 0)) as eor_single_termination_fee

    from
        {{ ref('stg_deel_public__invoice') }} as inv
        inner join {{ ref('stg_deel_public__contract') }} as c
            on
                inv.contract_id = c.contract_id
                and c.contract_type = 'eor'
        inner join {{ ref('stg_deel_public__eor_contracts') }} as eor_c
            on eor_c.contract_id = c.contract_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as es
            on
                eor_c.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join {{ ref('int_eor_management_commissions') }} as erev
            on eor_c.eor_contract_id = erev.eor_contract_id
        left join conversion_for_pricing_amount as cfpa
            on c.currency = cfpa.to_currency
        left join {{ ref('int_eors') }} as eor
            on eor_c.eor_id = eor.eor_id
        left join {{ ref('stg_deel_public__hourly_report') }} as hr
            on inv.invoice_id = hr.invoice_id
        left join {{ ref('stg_deel_mobility__subscriptions') }} as sub
            on c.contract_oid = sub.contract_oid
        left join {{ ref('stg_deel_public__invoice') }} as pi
            on
                inv.invoice_id = pi.reactivated_invoice_id
                and pi.invoice_id != 2022772    -- TODO: #806 Remove this filter -> https://letsdeel.slack.com/archives/C67KH2S7J/p1642081082347700
    where
        inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and inv.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')

    group by all
),

eor_conversion as (
    select
        e.report_id,
        e.transaction_id,
        e.invoice_id,
        e.invoice_oid,
        e.invoice_amount,
        e.invoice_currency,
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
        fxt.fx_rate_from_forex,
        coalesce(e.fx_rate_from_invoice, fxt.fx_rate_from_forex) as fx_rate,
        e.has_management_line_item,
        e.has_local_collection_line_item,
        e.original_management_fee,
        (e.original_management_fee > coalesce(
            e.mgmt_fee_from_eor_sow,
            e.mgmt_fee_from_eor_sow_usd * (nullif(e.mobility_management_fee, 0) / nullif(e.mobility_management_fee_usd, 0)),
            e.mgmt_fee_from_eor_sow_usd * fx_rate
        ))
        and mobility_management_fee is not null as mobility_fee_charged,
        coalesce(nullif(e.mobility_management_fee, 0), e.mobility_management_fee_usd * fx_rate) as mobility_fee,
        coalesce(nullif(e.mobility_management_fee_usd, 0), e.mobility_management_fee / fx_rate) as mobility_fee_usd,
        round(case
            when mobility_fee_charged
                then greatest(0, e.original_management_fee - mobility_fee)
            else e.original_management_fee
        end, 2) as management_fee,
        round(case
            when mobility_fee_charged
                then
                    greatest(0, e.original_management_fee / fx_rate - mobility_fee_usd)
            else e.original_management_fee / fx_rate
        end, 2) as management_fee_usd,
        coalesce(e.adjustments, 0) as adjustments,
        coalesce(e.adjustments / fx_rate, 0) as adjustments_usd,
        --invoices from 2022, manually adjusting once we can't fix the source from a long time ago
        case when e.invoice_id in (6171069, 8020315, 9980738, 9961054) then 0
            when management_fee > 0 then e.mobility_management_fee else 0 end as mobility_management_fee,
        case when e.invoice_id in (6171069, 8020315, 9980738, 9961054) then 0
            when management_fee > 0 then e.mobility_management_fee_usd else 0 end as mobility_management_fee_usd,
        coalesce(e.immigration_fees, 0) as imm_fees,
        coalesce(e.immigration_fees / fx_rate, 0) as imm_fees_usd,
        coalesce(e.expense_fees, 0) as expense_fees,
        coalesce(e.expense_fees / fx_rate, 0) as expense_fees_usd,
        coalesce(e.documentation_fees, 0) as documentation_fee,
        coalesce(e.documentation_fees / fx_rate, 0) as documentation_fee_usd,
        -- coalesce(e.standalone_fees, 0) as standalone_fees,
        -- coalesce(e.standalone_fees / fx_rate, 0) as standalone_fees_usd,
        coalesce(e.local_collection_fee, 0) as local_collection_fee,
        coalesce(e.local_collection_fee / fx_rate, 0) as local_collection_fee_usd,
        coalesce(e.off_boarding_fee, 0) as off_boarding_fee,
        coalesce(e.off_boarding_fee / fx_rate, 0) as off_boarding_fee_usd,
        coalesce(e.anytime_payroll_fee, 0) as anytime_payroll_fee,
        coalesce(e.anytime_payroll_fee / fx_rate, 0) as anytime_payroll_fee_usd,
        coalesce(e.setup_fee, 0) as setup_fee,
        coalesce(e.setup_fee / fx_rate, 0) as setup_fee_usd,
        coalesce(e.wet_ink_fee, 0) as wet_ink_fee,
        coalesce(e.wet_ink_fee / fx_rate, 0) as wet_ink_fee_usd,
        coalesce(e.foreign_currency_contract_fee, 0) as foreign_currency_contract_fee,
        coalesce(e.foreign_currency_contract_fee / fx_rate, 0) as foreign_currency_contract_fee_usd,
        coalesce(e.tax_ruling_fee, 0) as tax_ruling_fee,
        coalesce(e.tax_ruling_fee / fx_rate, 0) as tax_ruling_fee_usd,
        coalesce(e.eor_single_termination_fee, 0) as eor_single_termination_fee,
        coalesce(e.eor_single_termination_fee / fx_rate, 0) as eor_single_termination_fee_usd,
        e.original_eor_management_commission,
        e.has_work_visa,
        e.mgmt_fee_from_eor_sow,
        e.mgmt_fee_from_eor_sow_usd,
        case
            when e.eor_type = 'free' then 0
            when e.eor_name in ('Yves Pierre Leroy', 'Yves Leroy') then 0.25 -- DR-2450
            when e.eor_name = 'Credit Control' then 0.2 -- DR-3675
            when e.eor_name = 'Adam Craighill' then 0.2 -- DR-3675
            -- GO GLOBAL commission logic
            when split_part(e.eor_email, '@', 2) = 'goglobalgeo.com'
                then
                    case
                        when e.contract_currency = 'USD' and management_fee < 750 then 0.05
                        when e.contract_currency = 'USD' and management_fee >= 750 and invoice_issued_at < '2021-02-01' then 0.10
                        when e.contract_currency = 'USD' and management_fee >= 750 and invoice_issued_at >= '2021-02-01' then 0.18

                        when e.contract_currency = 'EUR' and management_fee < 600 then 0.05
                        when e.contract_currency = 'EUR' and management_fee >= 600 and invoice_issued_at < '2021-02-01' then 0.10
                        when e.contract_currency = 'EUR' and management_fee >= 600 and invoice_issued_at >= '2021-02-01' then 0.18

                        when management_fee_usd < 750 then 0.05
                        when management_fee_usd >= 750 and invoice_issued_at < '2021-02-01' then 0.10
                        when management_fee_usd >= 750 and invoice_issued_at >= '2021-02-01' then 0.18
                    end
            else e.eor_management_commission
        end as eor_management_commission
    from
        eor_invoices as e
        left join conversion as fxt
            on
                e.contract_currency = fxt.to_currency
                and fxt.conversion_date = e.invoice_issued_at::date
),

final as (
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
        fx_rate_from_forex,
        fx_rate,
        has_management_line_item,
        has_local_collection_line_item,
        management_fee,
        management_fee_usd,
        eor_management_commission,
        original_eor_management_commission,
        has_work_visa,
        mgmt_fee_from_eor_sow,
        adjustments,
        adjustments_usd,
        mobility_management_fee,
        mobility_management_fee_usd,
        -- old fields that Elijah removed from model (DR-7189)
        --iff(has_work_visa and mgmt_fee_from_eor_sow = 899 and management_fee_usd > 300, 300 * fx_rate, 0) as mobility_management_fee_old,
        --iff(has_work_visa and mgmt_fee_from_eor_sow = 899 and management_fee_usd > 300, 300, 0) as mobility_management_fee_usd_old,
        imm_fees + iff(mobility_fee_charged, mobility_fee, 0) as immigration_fees,
        imm_fees_usd + iff(mobility_fee_charged, mobility_fee_usd, 0) as immigration_fees_usd,
        imm_fees as immigration_fees_split,
        imm_fees_usd as immigration_fees_usd_split,
        expense_fees,
        expense_fees_usd,
        documentation_fee,
        documentation_fee_usd,
        -- standalone_fees,
        -- standalone_fees_usd,
        -- revenue stream id 56
        local_collection_fee,
        local_collection_fee_usd,

        -- revenue stream id 38
        immigration_fees + expense_fees + documentation_fee as mobility_revenue,
        immigration_fees_usd + expense_fees_usd + documentation_fee_usd as mobility_revenue_usd,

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

        --revenue_stream_id 149
        tax_ruling_fee,
        tax_ruling_fee_usd,

        --revenue_stream_id 172
        eor_single_termination_fee,
        eor_single_termination_fee_usd,

        -- revenue stream id 9
        management_fee * eor_management_commission + adjustments
        - iff(has_work_visa and mgmt_fee_from_eor_sow_usd = 899 and management_fee_usd > 300, 300 * fx_rate, 0) as amount,
        management_fee_usd * eor_management_commission + adjustments_usd
        - iff(has_work_visa and mgmt_fee_from_eor_sow_usd = 899 and management_fee_usd > 300, 300, 0) as amount_usd
    from eor_conversion
    order by 2
)

select *
from final
