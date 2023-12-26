-- int_contract_payable_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly', 'core']
  )
}}

with business_unit_contract_mapping as ( -- get all revenues records
    select distinct
        contract_type_main,
        business_unit
    from {{ ref('business_unit_contract_mapping') }}
),

base as (
    select
        i.invoice_id,
        c.contract_id,
        c.organization_id,
        i.issued_at,
        coalesce(
            date_trunc('month', first_value(i.issued_at) over (partition by i.contract_id order by i.issued_at)) = date_trunc('month', i.issued_at), false)
        as is_new_contract,
        c.contract_type_main as contract_type,
        c.is_shielded,
        c.is_premium,
        i.amount_usd,
        date_trunc(month, i.issued_at) as issued_month
    from {{ ref('int_contracts') }} as c
        left join {{ ref('base_invoices') }} as i
            on c.contract_id = i.contract_id
    where true
        and i.type not in ('EOR_DEPOSIT', 'SHIELD_DEPOSIT', 'REFUND_STATEMENT', 'CREDIT_NOTE')
        and i.issued_at is not null
        and c.contract_id > 0
        and i.issued_at <= date_trunc(month, current_date)
        and i.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['b.contract_id', 'b.issued_month', 'b.organization_id']) }} as unique_key,
        b.issued_month,
        b.contract_id,
        b.organization_id,
        bucm.business_unit,
        b.contract_type,
        b.is_shielded,
        b.is_premium,
        count(distinct b.invoice_id) as invoices_payable,
        round(sum(b.amount_usd), 2) as amount_usd_payable
    from base as b
        left join business_unit_contract_mapping as bucm
            on b.contract_type = bucm.contract_type_main
    group by all
)

select *
from final
