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
with eor_invoices as (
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
    coalesce(pi.issued_at, inv.issued_at, inv.created_at) as invoice_issued_at,
    object_construct('invoiceId', inv.invoice_id, 'status', inv.status, 'reactivatedInvoiceId', inv.reactivated_invoice_id) as payload,
    inv.currency as contract_currency,
    inv.profile_id,
    inv.team_id,
    inv.organization_id,
    eor.country as eor_country,
    eor_c.exclusivity_end,
    iff(eor_c.exclusivity_end > coalesce(pi.issued_at, inv.issued_at, inv.created_at), 'free', eor.eor_type) as eor_type,
    eor_c.employee_legal_name,
    eor_c.employee_email,
    eor.eor_email,
    eor.eor_name,
    eor_c.eor_management_commission,
    eor.original_eor_management_commission,
    eor_c.has_work_visa,
    eor_c.management_fee_usd as mgmt_fee_from_eor_sow,
    ifnull(sub.management_fee_amount, 0) as mobility_management_fee,
    ifnull(sub.management_fee_amount_usd, 0) as mobility_management_fee_usd,
    inv.currency_rates,
    iff(inv.currency_rates['rates'][inv.currency] is null and inv.currency like 'USD%', 1, inv.currency_rates['rates'][inv.currency]::numeric(38,8)) as rate,
    inv.currency_rates['risks'][inv.currency]::numeric(38, 8) as fx_risks,
    inv.currency_rates['risk']::numeric(38, 8) as fx_risk,
    rate * (1 + coalesce(fx_risks, fx_risk, 0)) as fx_rate_from_invoice,
    boolor_agg(sr.type = 'eor_management_fee' or (sr.type in ('other', 'additional_fee') and lower(sr.description) in ('extra management fee for local payment', 'management fee'))) as has_management_line_item, -- boolean field to flag if invoice has line items related to mgmt fee. this is to avoid importing $0 records when there is no mgmt related line item.
    boolor_agg(sr.type = 'local_collection_fee' and lower(sr.description) in ('local payment service')) as has_local_collection_line_item,
    sum(iff(sr.type = 'eor_management_fee', sr.amount, 0))
       + sum(iff(sr.type in ('other', 'additional_fee') and lower(sr.description) in ('extra management fee for local payment', 'management fee'), sr.amount, 0)) as management_fee, -- DR-2140, DR-4426 off cycle revenues generating data in a dedicated revenue column
    0 as adjustments,
    sum(iff(sr.type not in ('expense', 'bonus', 'allowance') and lower(sr.description) like any ('%immigration%processing%fee%', '%immigration%business%letter%'), sr.amount, 0)) +
        sum(iff(sr.type = 'mobility_immigration_processing_fee' and lower(sr.description) like any ('%applicant%cost%', '%dependent%cost%'), sr.amount, 0)) +
        sum(iff(sr.type in {{ immigration_fee_types }}, sr.amount, 0)) as immigration_fees,
    sum(iff(sr.type not in ('expense', 'bonus', 'allowance') and lower(sr.description) like any ('%government%statutory%legal%', '%government%fee%'), sr.amount, 0)) +
        sum(iff(sr.type in {{ expense_fee_types }}, sr.amount, 0)) as expense_fees,
    sum(iff(sr.type not in ('expense', 'bonus', 'allowance') and lower(sr.description) like any ('%documentation%fee%'), sr.amount, 0)) +
        sum(iff(sr.type in {{ documentation_fee_types }}, sr.amount, 0)) as documentation_fees,
    -- sum(iff(sr.type = {{ standalone_fee_type }}, sr.amount, 0)) as standalone_fees,
    sum(iff(sr.type = 'local_collection_fee', sr.amount, 0)) as local_collection_fee,
    sum(iff(sr.type = 'off_boarding_fee', sr.amount, 0)) as off_boarding_fee,
    sum(iff(sr.type = 'anytime_payroll_fee', sr.amount, 0)) as anytime_payroll_fee,
    sum(case
            when sr.type = 'setup_fee'
                and date_trunc('month', invoice_issued_at) >= '2023-08-01' then sr.amount ---- dynamic calculation only from 1st of Aug'23 - Executive decision
        else 0 end) as setup_fee,
    sum(iff(sr.type = 'wet_ink_fee', sr.amount, 0)) as wet_ink_fee,
    sum(iff(sr.type = 'foreign_currency_fee', sr.amount, 0)) as foreign_currency_contract_fee

  from
    {{ date_snapshot('invoices_snapshot', 'invoice_id') }} inv
    left join {{ ref('stg_deel_public__service_reports') }} sr
        on sr.invoice_id = inv.invoice_id

    join {{ date_snapshot('contract_snapshot', 'contract_id') }} c
        on sr.contract_id = c.contract_id
        and c.contract_type = 'eor'
    join {{ ref('base_eor_contracts') }} eor_c
        on eor_c.contract_id = c.contract_id
    left join {{ ref('dim_eors') }} eor
        on eor.eor_id = eor_c.eor_id

    left join {{ ref("stg_deel_mobility__subscriptions") }} as sub
        on sub.contract_oid = c.contract_oid
    left join {{ date_snapshot('invoices_snapshot', 'invoice_id') }} pi
        on pi.reactivated_invoice_id = inv.invoice_id
        and pi.invoice_id != 2022772    -- TODO: #806 Remove this filter -> https://letsdeel.slack.com/archives/C67KH2S7J/p1642081082347700
    where
        inv.contract_id in (-234, -235)
        and inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and inv.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')

    {{ dbt_utils.group_by(29) }}
),

eor_comission as (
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
        e.has_management_line_item,
        e.has_local_collection_line_item,
        e.management_fee as management_fee_usd,
        coalesce(e.adjustments, 0) as adjustments_usd,
        case when e.management_fee > 0 then e.mobility_management_fee_usd else 0 end as mobility_management_fee_usd,
        coalesce(e.immigration_fees, 0) as imm_fees_usd,
        coalesce(e.expense_fees, 0) as expense_fees_usd,
        coalesce(e.documentation_fees, 0) as documentation_fee_usd,
        -- coalesce(e.standalone_fees, 0) as standalone_fees,
        -- coalesce(e.standalone_fees / fx_rate, 0) as standalone_fees_usd,
        coalesce(e.local_collection_fee, 0) as local_collection_fee_usd,
        coalesce(e.off_boarding_fee, 0) as off_boarding_fee_usd,
        coalesce(e.anytime_payroll_fee, 0) as anytime_payroll_fee_usd,
        coalesce(e.setup_fee, 0) as setup_fee_usd,
        coalesce(e.wet_ink_fee, 0) as wet_ink_fee_usd,
        coalesce(e.foreign_currency_contract_fee, 0) as foreign_currency_contract_fee_usd,

        e.original_eor_management_commission,
        e.has_work_visa,
        e.mgmt_fee_from_eor_sow,
        case
            when e.eor_type = 'free' then 0
            when e.eor_name in ('Yves Pierre Leroy', 'Yves Leroy') then 0.25 -- DR-2450
            when e.eor_name = 'Credit Control' then 0.2 -- DR-3675
            when e.eor_name = 'Adam Craighill' then 0.2 -- DR-3675
            -- GO GLOBAL commission logic
            when split_part(e.eor_email, '@', 2) = 'goglobalgeo.com' then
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
        eor_invoices e
)

select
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
    -- standalone_fees,
    -- standalone_fees_usd,
    -- revenue stream id 56
    local_collection_fee_usd,

    -- revenue stream id 38
    immigration_fees_usd + expense_fees_usd + documentation_fee_usd as mobility_revenue_usd,

    -- revenue stream id 57
    off_boarding_fee_usd,

    -- revenue stream id 58
    anytime_payroll_fee_usd,

    -- revenue stream id 59
    setup_fee_usd,

    -- revenue stream id 60
    wet_ink_fee_usd,

     -- revenue stream id 62
    foreign_currency_contract_fee_usd,

    -- revenue stream id 9
    management_fee_usd * eor_management_commission + adjustments_usd -
        iff(has_work_visa and mgmt_fee_from_eor_sow = 899 and management_fee_usd > 300, 300, 0) as amount_usd
from eor_comission
order by 2
