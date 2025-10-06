-- int_prepaid_billing_invoices.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'hourly'
) }}

with invoices as (
    select *
    from {{ ref('int_sales_invoice_settlement') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['cc.organization_id', 'cc.prepaid_billing_client_contract_id', 
        'bp.prepaid_billing_period_id', 'bp.invoice_id']) }}
            as unique_key,
        cc.organization_id,
        cc.prepaid_billing_client_contract_id,
        cc.sync_reference as opportunity_id,
        bp.prepaid_billing_period_id as period_id,
        cc.status as contract_status,
        cc.is_superseding,
        iff( -- Some non-superseding contracts have this field filled with the original Opp ID (sync_reference)
            cc.is_superseding and cc.superseding_sync_reference != cc.sync_reference,
            cc.superseding_sync_reference,
            null
        ) as superseding_sync_reference,
        concat(
            cc.prepaid_billing_client_contract_id,
            '(' || left(cc.status, 1) || ')'
        ) as contract_id_with_status,

        cc.prepaid_amount_total + cc.amount_granted + cc.loyalty_credits + cc.partner_credits as total_order_cost,
        cc.billing_frequency,
        cc.invoices_per_year,

        cc.created_at::date as contract_created_at,
        cc.start_date::date as contract_start_at,
        cc.end_date::date as contract_end_at,
        datediff('year', cc.start_date, cc.end_date) as contract_length_years,

        dense_rank() over (partition by cc.prepaid_billing_client_contract_id order by bp.start_date) as billing_period,
        bp.start_date::date as period_start_date,
        bp.end_date::date as period_end_date,
        greatest_ignore_nulls(
            1, -- minimum year is 1
            case
                -- standard billing frequency
                when cc.invoices_per_year is not null then floor((billing_period - 1) / cc.invoices_per_year) + 1
                -- fallback compares the billing period date to the original contract's date
                else floor(
                    datediff(
                        'month',
                        cc.start_date::date,
                        -- add 1 day to period_start_date to avoid edge case where period_start_date's are consistently 1 day less than contract_start_date
                        dateadd(day, iff(day(period_start_date + interval '1 day') = day(contract_start_at), 1, 0), bp.start_date::date)
                    )
                    / 12 + 1
                )
            end
        ) as billing_year,
        bp.invoice_id,

        i.status as invoice_status,
        i.issued_at as invoice_issued_at,
        case
            when i.paid_at < '2024-12-01' then i.paid_at
            when i.is_paid_within_x_hours or i.is_within_payment_window then i.paid_at
            else i.money_received_at
        end as invoice_paid_at, -- this is to ensure we are only crediting when the money has been recieved by Deel. This was impleneted in December so is valid from 1/12/24
        convert_timezone('UTC', p.timezone, cc.created_at::timestamp) as contract_created_at_local,
        convert_timezone('UTC', p.timezone, invoice_paid_at::timestamp) as invoice_paid_at_local
    from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }} as cc

        left join {{ ref('stg_deel_public__prepaid_billing_periods') }} as bp
            on cc.prepaid_billing_client_contract_id = bp.prepaid_billing_client_contract_id

        left join invoices as i
            on bp.invoice_id = i.invoice_id

        left join {{ ref('base_organization') }} as bo
            on cc.organization_id = bo.organization_id

        left join {{ ref('int_profile') }} as p
            on bo.poc_profile_id = p.profile_id
)

select * from final
