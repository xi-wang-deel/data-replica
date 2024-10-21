-- int_sales_crediting_arr_contracts.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}


with final as (
    select
        c.organization_id,
        bo.account_id,
        bo.name as company_name,
        bo.netx_type,
        bo.netx_status,
        bo.has_early_invoice_processing,
        c.contract_id,
        c.status,
        c.contract_type_main,
        c.contract_type_group,
        c.contract_type,
        c.is_shielded,
        c.ic_is_premium_active,
        c.effective_date,
        c.created_at,
        case
            when c.contract_type_main = 'eor' then 'eor'
            when c.is_shielded then 'shield'
            when c.contract_type_main = 'ic' then 'contractor'
            else 'other'
        end as contract_category,
        ec.exclusivity_end::date as eor_exclusivity_end_date,
        coalesce(op.pricing_plan_name, tp.pricing_plan_name) as pricing_name,
        coalesce(tp.pricing_plan_fee, op.pricing_plan_fee) as pricing_plan_fee,
        ec.management_fee_usd as eor_management_fee_usd,
        ec.has_mobility_management_fee_subscription

    from {{ ref('int_contracts') }} as c
        left join {{ ref ('base_organization') }} as bo
            on c.organization_id = bo.organization_id

        left join {{ ref('int_eor_contracts') }} as ec
            on c.contract_id = ec.contract_id

        left join {{ ref('int_pricing_applied') }} as op -- Org level Contractor, EOR pricing
            on
                c.organization_id = op.organization_id
                and lower(op.product_type) = lower(contract_category)
                and op.organization_id is not null

        left join {{ ref('int_pricing_applied') }} as tp -- Team level Contractor, EOR pricing
            on
                c.team_id = tp.team_id
                and lower(tp.product_type) = lower(contract_category)
                and tp.team_id is not null

    where
        c.contract_type not in ('commission', 'employee', 'unknown', 'global_payroll')
        and c.organization_id not in (1, 3536) -- Remove Deel HQ Orgs 
)

select * from final
