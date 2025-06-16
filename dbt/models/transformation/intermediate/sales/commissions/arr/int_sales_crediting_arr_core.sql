-- int_sales_crediting_arr_core.sql
-- used for eor_exclusivity, eor_deel, eor_partner, shield_fixed, contractor_yc_discount, contractor
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with

first_payments as (
    select
        contract_id,
        min(case when is_paid_within_x_hours or is_within_payment_window then paid_at else money_received_at end) as first_payment_date,
        min(
            case
                when type = 'PAYMENT' and is_paid_within_x_hours or is_within_payment_window then paid_at when
                    type = 'PAYMENT'
                    then money_received_at
            end
        )
            as first_payroll_date,
        min(
            case
                when type = 'EOR_DEPOSIT' and is_paid_within_x_hours or is_within_payment_window then paid_at when
                    type = 'EOR_DEPOSIT'
                    then money_received_at
            end
        )
            as first_eor_deposit_date,
        min(
            case
                when type = 'SHIELD_DEPOSIT' and is_paid_within_x_hours or is_within_payment_window then paid_at when
                    type = 'SHIELD_DEPOSIT'
                    then money_received_at
            end
        )
            as first_shield_deposit_date,
        min(case when type = 'SHIELD_DEPOSIT' then amount_usd end) as first_shield_deposit_amount
    from {{ ref('int_sales_invoice_settlement') }} -- we don't need the is_payment_credit_date from the crediting value stream seed here as all are credited on paid_at
    group by 1
),

contracts as (
    select *
    from {{ ref('int_sales_crediting_arr_contracts') }}
),

shield_contracts as (
    select *
    from {{ ref('int_shield_msa') }}
    qualify (row_number() over (partition by contract_id order by sow_created_at desc) = 1) -- needed as there is an ammendment to sow contract that created a new line in int_shield_msa
),

contractor_revenue as (
    select
        contract_id,
        revenue_in_usd,
        sales_revenue_date,
        row_number() over (partition by contract_id order by sales_revenue_date, revenue_date) as row_num --used to select the first contractor revenue for the contract
    from {{ ref('fact_revenues_base') }}
    where revenue_stream_id = 28
),

core_credits_working as (
    select
        ct.organization_id,
        ct.contract_id,
        ct.contract_category,
        iff(sp.platform_fee_type = 'fixed', sp.platform_fee, null) as shield_fixed_fee,
        iff(sp.platform_fee_type = 'percentage', sp.platform_fee / 100, null) as shield_percentage_fee,
        -- crediting_value_rule assignment
        case
            when ct.contract_category = 'eor' and ct.eor_exclusivity_end_date is not null
                then 'eor_exclusivity'
            when ct.contract_category = 'eor'
                then 'eor_deel'
            when ct.contract_category = 'shield' and ct.contract_type_group = 'fixed'
                then 'shield_fixed'
            when ct.contract_category = 'contractor' and ct.contractor_pricing_plan_name in ('YC Alumni', 'YC21')
                then 'contractor_yc_discount'
            when ct.contract_category = 'contractor'
                then 'contractor'
        end as crediting_value_rule,
        -- crediting_date assignment
        case
            when ct.contract_category = 'eor' then least_ignore_nulls(fp.first_eor_deposit_date, fp.first_payroll_date, fp.first_payment_date) --removing the conditions here as all are netx_status = 'Active'
            when crediting_value_rule = 'shield_fixed' then least_ignore_nulls(fp.first_shield_deposit_date, fp.first_payment_date)
            else fp.first_payment_date
        end as crediting_date,

        -- crediting mrr determination
        case crediting_value_rule
            when 'eor_deel' then coalesce(ct.eor_management_fee_usd, ct.eor_pricing_plan_fee)
            when 'eor_exclusivity' then 250
            when 'contractor' then coalesce(nullif(frb.revenue_in_usd, 0), ct.contractor_pricing_plan_fee)
            when 'contractor_yc_discount' then coalesce(nullif(frb.revenue_in_usd, 0), ct.contractor_pricing_plan_fee) / 2
            when
                'shield_fixed'
                then greatest_ignore_nulls(shield_fixed_fee, (fp.first_shield_deposit_amount * shield_percentage_fee), sp.minimum_platform_fee)
        end as crediting_mrr

    from contracts as ct

        left join first_payments as fp
            on ct.contract_id = fp.contract_id

        left join shield_contracts as sp
            on ct.shield_msa_contract_id = sp.contract_id

        left join contractor_revenue as frb
            on
                ct.contract_id = frb.contract_id
                and crediting_date::date = frb.sales_revenue_date::date
                and frb.row_num = 1

    where crediting_value_rule is not null

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['c.organization_id', 'c.contract_id', 'c.crediting_value_rule']) }} as uid,
        c.organization_id,
        c.contract_id,
        c.contract_id::string as contract_id_str,-- added to allow for deel it string contract ids and not disrupt the daily snapshot
        c.contract_category,
        cv.revenue_stream_id,
        c.crediting_value_rule,
        c.crediting_date::date as crediting_date,
        c.crediting_mrr
    from core_credits_working as c

        left join {{ ref('crediting_value_rev_streams') }} as cv
            on c.crediting_value_rule = cv.crediting_value_rule

    where c.crediting_date >= '2024-12-01'
)

select * from final
