--int_revenue_reports.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with final as (
    --unifying hourly and service reports together
    select
        hourly_report_id as report_id,
        contract_id,
        invoice_id,
        hourly_report_uuid as public_id,
        lower(description) as description,
        type,
        status,
        currency,
        fx_rate,
        'hourly_reports' as source,
        total as report_total,
        total_usd as report_total_usd,
        service_period,
        shield_source_contract_id,
        --We don't have a way to connect directly the mobility subscription fee in hourly report. We'll do in a more advanced step in this model
        null as mobility_fee,
        null as mobility_fee_usd
    from {{ ref('int_hourly_report') }}
    where
        status in ('pending', 'preprocessing', 'processing', 'paid', 'open', 'approved')
        and type not in ('expense', 'bonus', 'allowance', 'work')

    union all

    select
        coalesce(pf.platform_fee_id, sr.servicereports_id) as report_id,
        sr.contract_id,
        sr.invoice_id,
        sr.public_id,
        lower(sr.description) as description,
        --isolating the eor management fee as source of mobility monthly fees once they are merged together avoiding conflicts
        case
            when
                sr.type = 'eor_management_fee'
                and coalesce(pf.amount, ib.mobility_monthly_fee) > 0
                then 'mobility_monthly_fee'
            else sr.type
        end as type,
        sr.status,
        'USD' as currency,
        1 as fx_rate,
        'service_reports' as source,
        sr.amount as report_total,
        iff(sr.type = 'eor_visa_management_fee', sr.amount / i.conversion_rate, sr.amount) as report_total_usd,
        to_date(sr.period_id || '-01') as service_period,
        null as shield_source_contract_id,
        --The source of mobility subscription fee changed over time, so we need to use platform fees and billing invoices. This is because mobility fee
        --is merged with EOR Management Fee, so this structure help us to separate both
        iff(sr.type = 'eor_management_fee', coalesce(pf.amount, ib.mobility_monthly_fee), 0) as mobility_fee,
        iff(sr.type = 'eor_management_fee', coalesce(pf.amount, ib.mobility_monthly_fee / i.conversion_rate), 0) as mobility_fee_usd
    from {{ ref('stg_deel_public__service_reports') }} as sr
        left join {{ ref('stg_deel_public__platform_fees') }} as pf
            on
                sr.servicereports_id = pf.service_report_id
                and pf.fee_type = 'MOBILITY_FEE'
        inner join {{ ref('int_child_invoices') }} as i
            on sr.invoice_id = i.invoice_id
        left join {{ ref('stg_deel_billing__fee_billing_invoices') }} as ib
            on i.invoice_oid = ib.invoice_oid
    where
        i.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and sr.type not in ('expense', 'bonus', 'allowance', 'work')
)

select
    {{ dbt_utils.generate_surrogate_key(['report_id', 'invoice_id', 'source', 'type']) }} as unique_key,
    *
from final
