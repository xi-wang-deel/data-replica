-- int_sales_crediting_arr_core.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with first_payments as (
    select
        contract_id,
        min(paid_at) as first_payment_date,
        min(case when type = 'PAYMENT' then issued_at end) as first_payroll_date,
        min(case when type = 'EOR_DEPOSIT' then paid_at end) as first_eor_deposit_date,
        min(case when type = 'SHIELD_DEPOSIT' then paid_at end) as first_shield_deposit_date,
        min(case when type = 'SHIELD_DEPOSIT' then amount_usd end) as first_shield_deposit_amount
    from {{ ref('base_invoices') }}
    where
        type not in ('CREDIT_NOTE', 'REFUND_STATEMENT')
        and status not in ('failed', 'refunded')
        and issued_at <= current_date
    group by 1

),

contracts as (
    select *
    from {{ ref('int_sales_crediting_arr_contracts') }}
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
            when ct.contract_category = 'contractor' and ct.pricing_name in ('YC Alumni', 'YC21')
                then 'contractor_yc_discount'
            when ct.contract_category = 'contractor'
                then 'contractor'
        end as crediting_value_rule,
        -- add mapping for revenue_stream_id here

        -- crediting_date assignment
        case
            when ct.contract_category = 'eor' then least_ignore_nulls(fp.first_eor_deposit_date, fp.first_payroll_date, fp.first_payment_date) --removing the conditions here as all are netx_status = 'Active'
            when crediting_value_rule = 'shield_fixed' then least_ignore_nulls(fp.first_shield_deposit_date, fp.first_payment_date)
            else fp.first_payment_date
        end as crediting_date,

        -- crediting mrr determination
        case crediting_value_rule
            when 'eor_deel' then coalesce(ct.eor_management_fee_usd, ct.pricing_plan_fee)
            when 'eor_exclusivity' then 250
            when 'contractor' then ct.pricing_plan_fee
            when 'contractor_yc_discount' then ct.pricing_plan_fee / 2
            when
                'shield_fixed'
                then greatest_ignore_nulls(shield_fixed_fee, (fp.first_shield_deposit_amount * shield_percentage_fee), sp.minimum_platform_fee)
        end as crediting_mrr

    from contracts as ct

        left join first_payments as fp
            on ct.contract_id = fp.contract_id

        left join {{ ref('int_shield_msa') }} as sp
            on ct.contract_id = sp.contract_id

    where crediting_value_rule is not null

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['c.organization_id', 'c.contract_id', 'c.crediting_value_rule']) }} as uid,
        c.organization_id,
        c.contract_id,
        c.contract_category,
        cv.revenue_stream_id,
        c.crediting_value_rule,
        c.crediting_date,
        c.crediting_mrr
    from core_credits_working as c

        left join {{ ref('crediting_value_rev_streams') }} as cv
            on c.crediting_value_rule = cv.crediting_value_rule

    where c.crediting_date >= '2024-06-01'
)

select * from final
