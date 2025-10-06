--int_rev_eor_mob_monthly_fee.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly']
) }}

with reports as (
    select * from {{ ref('int_revenue_reports') }}
),

line_item as (
    select
        invoice_id,
        report_id,
        line_item_id,
        description,
        type,
        iff(type = 'EOR_MANAGEMENT_FEE', total, 0) as eor_total,
        iff(type = 'EOR_VISA_MANAGEMENT_FEE', total, 0) as mob_total
    from {{ ref('stg_deel_public__invoice_line_item') }}
    where type in ('EOR_MANAGEMENT_FEE', 'EOR_VISA_MANAGEMENT_FEE') and deleted_at is null
),

child_invoices as (
    select * from {{ ref('int_child_invoices') }}
    where
        type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')
        and status in ('pending', 'preprocessing', 'processing', 'paid', 'open', 'credited', 'refunded')
),

base as (
    select
        li.line_item_id,
        li.invoice_id,
        rp.contract_id,
        ci.organization_id,
        li.type as line_item_type,
        li.description,
        ci.currency,
        ci.status as invoice_status,
        case
        -- GO GLOBAL commission logic
            when split_part(eor.eor_email, '@', 2) = 'goglobalgeo.com'
                then
                    case
                    --The logic for Go Global got changed in Feb2021. Previously it was 10% and currently it's 18% for USD 750, if it's less it will be 5%
                        when ci.currency = 'USD' and coalesce(ib.eor_monthly_fee, li.eor_total) < 750 then 0.05
                        when ci.currency = 'USD' and coalesce(ib.eor_monthly_fee, li.eor_total) >= 750 and ci.issued_at < '2021-02-01' then 0.10
                        when ci.currency = 'USD' and coalesce(ib.eor_monthly_fee, li.eor_total) >= 750 and ci.issued_at >= '2021-02-01' then 0.18
                        --Same applies for EUR, the only change it's the amount that will be EUR 600
                        when ci.currency = 'EUR' and coalesce(ib.eor_monthly_fee, li.eor_total) < 600 then 0.05
                        when ci.currency = 'EUR' and coalesce(ib.eor_monthly_fee, li.eor_total) >= 600 and ci.issued_at < '2021-02-01' then 0.10
                        when ci.currency = 'EUR' and coalesce(ib.eor_monthly_fee, li.eor_total) >= 600 and ci.issued_at >= '2021-02-01' then 0.18
                    end
            else cm.eor_management_commission
        end as eor_management_commission_mod,
        ci.issued_at,
        true as is_revenue_recognizable,
        ci.conversion_rate,
        --If the management fee is merged with mobility fee, the equivalent eor management fee will live in ib.eor_monthly_fee
        --Here we get the equivalent EOR Mgmt Fee charged, extract the amount refunded and multiply by the commission
        coalesce(ib.eor_monthly_fee, li.eor_total) * eor_management_commission_mod as eor_amount_in_local_currency,
        div0null(coalesce(ib.eor_monthly_fee, li.eor_total), ci.conversion_rate) * eor_management_commission_mod as eor_revenue_in_usd,
        coalesce(ib.mobility_monthly_fee, li.mob_total) as mob_amount_in_local_currency,
        div0null(coalesce(ib.mobility_monthly_fee, li.mob_total), ci.conversion_rate) as mob_revenue_in_usd


    from line_item as li
        left join child_invoices as ci
            on li.invoice_id = ci.invoice_id
        left join {{ ref('stg_deel_billing__fee_billing_invoices') }} as ib
            on ci.invoice_oid = ib.invoice_oid
        left join reports as rp
            on li.report_id = rp.public_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on
                rp.contract_id = c.contract_id
                and c.contract_type = 'eor'
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_c
            on c.contract_id = eor_c.contract_id
        left join {{ ref('int_eors') }} as eor
            on eor_c.eor_id = eor.eor_id
        left join {{ ref('int_eor_management_commissions') }} as cm
            on eor_c.eor_contract_id = cm.eor_contract_id

    where
        ci.issued_at < current_date()
    group by all
),

final as (
    select
    -- IDs
        line_item_id,
        invoice_id,
        contract_id,
        organization_id,
        9 as revenue_stream_id,

        -- Strings
        line_item_type,
        description,
        currency,
        invoice_status,

        -- Dates
        issued_at::date as revenue_date,
        issued_at as revenue_date_ts,
        issued_at::date as sales_revenue_date,

        --Booleans
        is_revenue_recognizable,

        --Numbers
        conversion_rate,
        eor_amount_in_local_currency as amount_in_local_currency,
        eor_revenue_in_usd as revenue_in_usd

    from base
    where revenue_in_usd != 0

    union all

    select
    -- IDs
        line_item_id,
        invoice_id,
        contract_id,
        organization_id,
        38 as revenue_stream_id,

        -- Strings
        line_item_type,
        description,
        currency,
        invoice_status,

        -- Dates
        issued_at::date as revenue_date,
        issued_at as revenue_date_ts,
        issued_at::date as sales_revenue_date,

        --Booleans
        is_revenue_recognizable,

        --Numbers
        conversion_rate,
        mob_amount_in_local_currency as amount_in_local_currency,
        mob_revenue_in_usd as revenue_in_usd

    from base
    where revenue_in_usd != 0
)

select
    {{ dbt_utils.generate_surrogate_key(['line_item_id', 'invoice_id', 'revenue_stream_id']) }} as unique_key,
    *
from final
