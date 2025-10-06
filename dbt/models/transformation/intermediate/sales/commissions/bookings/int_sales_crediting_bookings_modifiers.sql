-- int_sales_crediting_bookings_modifiers
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'salesforce'
) }}

with

bookings_modifiers as (
    select * from {{ ref('stg_deel_public__my_sales_bookings_modifiers') }}
),

final as (
    select
        bm.* exclude (credited_owner_id),
        coalesce(bm.credited_owner_id, b.crediting_owner_id) as credited_owner_id,
        b.crediting_owner_job_title as credited_owner_job_title
    from bookings_modifiers as bm
        left join {{ ref('stg_deel_public__my_sales_bookings') }} as b
            on bm.credit_id = b.credit_id
)

select * from final
