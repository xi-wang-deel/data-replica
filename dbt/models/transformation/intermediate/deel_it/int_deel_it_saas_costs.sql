-- int_deel_it_saas_costs

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with tcv as (

    select
        invoice_entry_id,
        tcv_usd
    from {{ ref('int_deel_it_services_tcv') }}
    where invoice_entry_type = 'saas'

),

final as (

    select
        invoice_entry_id,
        tcv_usd,
        tcv_usd * 0.1 as saas_cost_usd
    from tcv

)

select * from final
