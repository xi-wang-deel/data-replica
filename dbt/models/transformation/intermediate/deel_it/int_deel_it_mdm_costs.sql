-- int_deel_it_mdm_costs

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with invoice_entries as (

    select
        id as invoice_entry_id,
        quantity
    from {{ ref('stg_deel_it_public__invoice_entries') }}
    where
        invoice_entry_type = 'mdm'

),

final as (

    select
        invoice_entry_id,
        (
            greatest(27, (((quantity - 50) / 200) * 25) + 25)
            + (greatest(27 * 2, (((quantity - 50) / 200) * 50) + 50) / 12)
            + (quantity * 3)
        ) as mdm_cost_usd
    from invoice_entries

)

select * from final
