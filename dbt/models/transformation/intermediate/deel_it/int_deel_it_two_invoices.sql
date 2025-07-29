-- int_deel_it_two_invoices

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with invoices as (

    select
        id,
        reference_id
    from {{ ref('stg_deel_it_public__invoices') }}

),

invoice_references as (

    select
        id,
        reference
    from {{ ref('stg_deel_it_public__invoice_references') }}

),

final as (

    select
        invoices.id,
        case
            when invoice_references.reference is null
                then null
            when lower(invoice_references.reference) like '%two%'
                then true
            when lower(invoice_references.reference) not like '%two%'
                then false
        end as is_two_invoice
    from invoices
        left join invoice_references
            on invoices.reference_id = invoice_references.id

)

select *
from final
