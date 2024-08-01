-- int_contract_payable_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly', 'core']
  )
}}

with saas_fees as (
    select
        parent_invoice_id,
        transformed_contract_oid,
        min(issued_at) as min_issued
    from {{ ref('base_invoices') }}
    where
        contract_id = -208
        and status in ('processing', 'paid')
    group by 1, 2

),

base as (
    select
        i.invoice_id,
        c.contract_id,
        c.organization_id,
        coalesce(bucm.business_unit, 'no_business_unit_attributed') as business_unit,
        case
            when bucm.primary_product_code is null then 'no_primary_product_attributed'
            when c.contract_type_main = 'ic' and c.is_shielded = true then 'shd'
            else bucm.primary_product_code
        end as primary_product_code,
        case
            when c.contract_type_main = 'ic' then least(i.issued_at, sf.min_issued)
            else i.issued_at
        end as issued_at,
        coalesce(
            date_trunc('month', first_value(i.issued_at) over (partition by i.contract_id order by i.issued_at)) = date_trunc('month', i.issued_at),
            false
        )
            as is_new_contract,
        c.contract_type_main as contract_type,
        c.is_shielded,
        c.ic_is_premium_active,
        i.amount_usd,
        date_trunc(month, i.issued_at) as issued_month,
        case
            --request made by business controls to keep the payable status aligned with how we recognize revenue from those streams[
            when c.contract_type_main = 'ic' and i.status in ('processing', 'paid') then true
            when c.contract_type_main = 'gp' and i.status in ('pending', 'preprocessing', 'processing', 'paid') then true
            when c.contract_type_main not in ('gp', 'ic') and i.status in ('pending', 'preprocessing', 'processing', 'paid', 'open') then true
            else false
        end as is_rev_recognition_aligned
    from {{ ref('int_contracts') }} as c
        left join {{ ref('base_invoices') }} as i
            on c.contract_id = i.contract_id
        left join {{ ref('business_unit_contract_mapping') }} as bucm
            on i.final_invoice_contract_type = bucm.contract_type
        left join saas_fees as sf
            on
                i.parent_invoice_id = sf.parent_invoice_id
                and c.contract_oid = sf.transformed_contract_oid
    where
        true
        and i.type not in ('EOR_DEPOSIT', 'SHIELD_DEPOSIT', 'REFUND_STATEMENT', 'CREDIT_NOTE')
        and i.issued_at is not null
        and c.contract_id > 0
        and date_trunc(month, i.issued_at) <= date_trunc(month, current_date)
        and is_rev_recognition_aligned = true

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contract_id', 'issued_month', 'organization_id', 'primary_product_code']) }} as unique_key,
        issued_month as reporting_month,
        issued_month,
        contract_id,
        organization_id,
        business_unit,
        primary_product_code,
        contract_type,
        is_new_contract,
        is_shielded,
        ic_is_premium_active,
        count(distinct invoice_id) as invoices_payable,
        round(sum(amount_usd), 2) as amount_usd_payable
    from base
    group by all
)

select *
from final
