-- rev_mobility.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- Mobility Report Types --

{% set mobility_services = ('mobility_notification_general','mobility_notification_prefecture_notification',
    'mobility_document_issuance','mobility_document_management','mobility_document_review', 'mobility_immigration_dependant',
    'mobility_immigration_dependant_renewal','mobility_immigration_employer_transfer','mobility_immigration_fast_track',
    'mobility_immigration_processing_fee', 'mobility_immigration_renewal_extension',
    'mobility_immigration_visa_cancellation','mobility_immigration_work_permit', 'mobility_notification_change_of_employer',
    'mobility_business_visa_document_preparation', 'mobility_business_visa_issuance', 'mobility_business_visa_travel_letter',
    'mobility_document_preparation', 'mobility_h1_b_lottery', 'mobility_document_collection', 'mobility_immigration_consultation',
    'mobility_notification_prefecture', 'mobility_business_visa_application')
    %}

{% set government_fees = ('mobility_expense_government_fees', 'mobility_expense_mail_transportation',
    'mobility_expense_printing', 'mobility_expense_translation', 'mobility_expense_other', 'mobility_government_statutory_legal_fee', 'mobility_uscis_premium_processing')
    %}

--Forex to make the conversion to USD on pricing
with conversion_for_pricing_amount as (
    select
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where conversion_date::date = current_date - interval '1 day'
),

--Bringing hourly/services together already splitting EOR Mgmt Fee and Mobility
reports as (
    select * from {{ ref('int_revenue_reports') }}
),

--Revenue stream assigment based on the service reports
reports_as_streams as (
    select
        report_id,
        contract_id,
        invoice_id,
        description,
        type,
        status,
        currency,
        --Important to mention that we need to check the report type or the description to recognize revenue due to the product structure in the past
        case
            when type in {{ mobility_services }} then 'mobility_services'
            when
                type not in {{ mobility_services }}
                and description like any ('%documentation%fee%', '%immigration%processing%fee%', '%immigration%business%letter%')
                then 'mobility_services'
            when type in {{ government_fees }} then 'mobility_government_fees'
            when
                type in ('legal_fee', 'other')
                and lower(description) in ('%government%statutory%legal%', '%government%fee%')
                then 'mobility_government_fees'
            when type in ('management_fee', 'eor_one_off_management_fee') and source = 'hourly_reports' then 'mobility_monthly_fee'
            when
                type in ('other', 'additional_fee')
                and source = 'hourly_reports' and description in ('extra management fee for local payment', 'management fee')
                then 'mobility_monthly_fee'
            when type in ('mobility_monthly_fee', 'eor_visa_management_fee') then type
        end as mobility_type,
        type as report_type,
        fx_rate,
        report_total,
        report_total_usd,
        mobility_fee,
        mobility_fee_usd
    from reports
    where mobility_type is not null and type not in ('task', 'milestone')
),

--Joining the hourly/service reports structure with invoices
reports_with_invoices as (
    select
        ras.*,
        inv.transaction_id,
        inv.profile_id,
        inv.issued_at::date as issued_date,
        inv.issued_at,
        inv.organization_id,
        coalesce(et.country, eor_c.employment_country) as employment_country,
        inv.status as invoice_status,
        inv.payment_method,
        --mobility price in the mobility subscription table
        coalesce(sub.management_fee_amount, 0) as mobility_management_fee,
        coalesce(sub.management_fee_amount_usd, 0) as mobility_management_fee_usd,
        --eor price from the eor sow table
        coalesce(es.eor_management_fee, es.management_fee) as mgmt_fee_from_eor_sow,
        round(
            coalesce(
                es.eor_management_fee_usd, es.management_fee_usd, iff(c.currency ilike 'USD%', es.management_fee, es.management_fee / cfpa.fx_rate)
            )
        ) as mgmt_fee_from_eor_sow_usd,
        --Here we compare what was charged vs the price for mobility and eor. With that, we are able to say if mobility was charged or not
        --If the amount charged is higher than the EOR price, we can assume mobility was charged together
        coalesce(
            ras.mobility_type = 'mobility_monthly_fee'
            and (
                ras.report_total_usd > coalesce(
                    mgmt_fee_from_eor_sow_usd, 599 --standard eor price
                )
                and mobility_management_fee is not null
            ), false
        ) as is_mobility_fee_charged
    from reports_as_streams as ras
        left join {{ ref('int_child_invoices') }} as inv
            on ras.invoice_id = inv.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on
                ras.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_c
            on c.contract_id = eor_c.contract_id
        left join {{ ref('stg_deel_public_eor__eor_sow') }} as es
            on
                eor_c.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join conversion_for_pricing_amount as cfpa
            on c.currency = cfpa.to_currency
        left join {{ ref('stg_deel_mobility__subscriptions') }} as sub
            on c.contract_oid = sub.contract_oid
        left join {{ ref('int_employment_terms') }} as et
            on
                c.contract_id = et.contract_id
                and et.is_active_employment_term
    where
        inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and inv.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')
),

--We get the last document type id for every case
last_document_visa as (
    select
        case_id,
        document_type_id
    from {{ ref('stg_deel_mobility__immigration_wallet_versions') }}
    qualify row_number() over (partition by case_id order by created_at desc) = 1
),

all_mobility_invoices as (
    select
        pq.process_id,
        coalesce(pq.invoice_id, pp.invoice_id) as invoice_id
    from
        {{ ref('stg_deel_mobility__process_quotes') }} as pq
        left join {{ ref('stg_deel_mobility__payment_plans') }} as pp
            on pq.quote_id = pp.process_quote_id
    where coalesce(pq.invoice_id, pp.invoice_id) is not null
    group by 1, 2
),

--Connecting the invoices with the visa information. This will be used the revenue recognition in the future once product finishes a few integrations
invoices_with_visas as (
    select
        mi.*,
        c.case_id,
        c.status as case_status,
        c_types.case_type_friendly_name as case_type_name,
        c.country as case_country,
        status.process_status_friendly_name as process_status,
        dt.document_type_name as visa_type
    from reports_with_invoices as mi
        left join all_mobility_invoices as pq
            on mi.invoice_id = pq.invoice_id
        left join {{ ref('stg_deel_mobility__processes') }} as p
            on pq.process_id = p.process_id
        left join {{ ref('stg_deel_mobility__process_status_updates') }} as updates
            on p.last_process_status_update_id = updates.process_status_update_id
        left join {{ ref('stg_deel_mobility__process_statuses') }} as status
            on updates.process_status_id = status.process_status_id
        left join {{ ref('stg_deel_mobility__cases') }} as c
            on p.case_id = c.case_id
        left join last_document_visa as ldv
            on c.case_id = ldv.case_id
        left join {{ ref('stg_deel_mobility__document_types') }} as dt
            on coalesce(ldv.document_type_id, c.visa_type_id) = dt.document_type_id
        left join {{ ref('stg_deel_mobility__case_types') }} as c_types
            on c.case_type_id = c_types.case_type_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['report_id', 'invoice_id']) }} as unique_key,
        null as line_item_id,
        transaction_id,
        report_id,
        profile_id,
        invoice_id,
        contract_id,
        organization_id,
        case
            when mobility_type in ('mobility_monthly_fee', 'eor_visa_management_fee') then 38
            when mobility_type = 'mobility_services' then 144
        end as revenue_stream_id,

        -- Strings
        currency,
        null as line_item_type,
        invoice_status,
        payment_method,
        mobility_type,
        report_type,
        coalesce(case_country, employment_country) as employment_country,
        case_id,
        case_status,
        case_type_name,
        process_status,
        visa_type,

        -- Numbers
        fx_rate,
        coalesce(case
            when
            --invoices from 2022, manually adjusting once we can't fix the source from a long time ago
                invoice_id in (6171069, 8020315, 9980738, 9961054) then 0
            when
            --we had the mobility fee merged with eor in the past, so here we are bringing the amount charged for mobility and when we don't have, we use the mobility price
                mobility_type = 'mobility_monthly_fee'
                and is_mobility_fee_charged = true then coalesce(mobility_fee, mobility_management_fee)
            when
                mobility_type = 'mobility_monthly_fee'
                and is_mobility_fee_charged = false then 0
            else report_total
        end, 0) as amount_charged_lc,
        coalesce(case
            --invoices from 2022, manually adjusting once we can't fix the source from a long time ago
            when invoice_id in (6171069, 8020315, 9980738, 9961054) then 0
            when
            ---we had the mobility fee merged with eor in the past, so here we are bringing the amount charged for mobility and when we don't have, we use the mobility price
                mobility_type = 'mobility_monthly_fee'
                and is_mobility_fee_charged = true then coalesce(mobility_fee_usd, mobility_management_fee_usd)
            when
                mobility_type = 'mobility_monthly_fee'
                and is_mobility_fee_charged = false then 0
            else report_total_usd
        end, 0) as amount_charged_usd,
        --mobility government fees won't be recognized as revenues, but we need to store them. So they will how the amounts on amount charged but zero on the revenues
        iff(mobility_type = 'mobility_government_fees', 0, amount_charged_lc) as revenue_in_local_currency,
        iff(mobility_type = 'mobility_government_fees', 0, amount_charged_usd) as revenue_in_usd,

        -- Timestamps
        issued_date as revenue_date,
        issued_date as sales_revenue_date,
        issued_date as invoice_issued_date,
        issued_at as revenue_date_ts,
    from invoices_with_visas
)

select * from final
