-- int_sales_crediting_arr_contracts.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

{% set products = ["mobility", "eor", "premium", "contractor"] %}

with pricing as (
    select
        organization_id,
        {% for product in products %}
            max(case when lower(product_type) = '{{ product }}' then pricing_plan_fee end) as {{ product }}_fee,
            max(case when lower(product_type) = '{{ product }}' then pricing_plan_name end) as {{ product }}_name,
        {% endfor %}
        team_id
    from {{ ref('int_pricing_applied') }}
    group by all
),

final as (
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
        coalesce(tp.mobility_name, op.mobility_name) as mob_pricing_plan_name,
        coalesce(tp.eor_name, op.eor_name) as eor_pricing_plan_name,
        coalesce(tp.premium_name, op.premium_name) as premium_pricing_plan_name,
        coalesce(tp.contractor_name, op.contractor_name) as contractor_pricing_plan_name,
        coalesce(tp.mobility_fee, op.mobility_fee) as mob_pricing_plan_fee,
        coalesce(tp.eor_fee, op.eor_fee) as eor_pricing_plan_fee,
        coalesce(tp.premium_fee, op.premium_fee) as premium_pricing_plan_fee,
        coalesce(tp.contractor_fee, op.contractor_fee) as contractor_pricing_plan_fee,
        ec.management_fee_usd as eor_management_fee_usd,
        ec.has_mobility_management_fee_subscription,
        c.shield_msa_contract_id

    from {{ ref('int_contracts') }} as c
        left join {{ ref ('base_organization') }} as bo
            on c.organization_id = bo.organization_id

        left join {{ ref('int_eor_contracts') }} as ec
            on c.contract_id = ec.contract_id

        left join pricing as op -- Org level Contractor, EOR pricing
            on
                c.organization_id = op.organization_id
                and op.organization_id is not null

        left join pricing as tp -- Team level Contractor, EOR pricing
            on
                c.team_id = tp.team_id
                and tp.team_id is not null

    where
        c.contract_type not in ('commission', 'employee', 'unknown', 'global_payroll')
        and c.organization_id not in (1, 3536) -- Remove Deel HQ Orgs 
)

select * from final
