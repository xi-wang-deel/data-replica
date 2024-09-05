-- stg_payspace_s3__revenue_line_stats.sql

{{
  config(
    materialized = 'table',
    schema = 'payspace_s3',
    unique_key = 'unique_key',
    tags = ['daily']
  )
}}

with union_seeds as (
    select *
    from {{ ref('march24_revenue_line_stats') }}

    union all

    select *
    from {{ ref('april24_revenue_line_stats') }}

    union all

    select *
    from {{ ref('may24_revenue_line_stats') }}

    union all

    select *
    from {{ ref('june24_revenue_line_stats') }}

    union all

    select *
    from {{ ref('july24_revenue_line_stats') }}

    union all

    select *
    from {{ ref('august24_revenue_line_stats') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['companygroupid', 'companyid', 'transyearmonth', 'lineitemdescription',
            'lineitemdescriptionmanual']) }} as unique_key,
        companygroupid as payspace_organization_id,
        companyid as payspace_entity_id,

        -- Strings
        companyname as payspace_entity_name,
        lineitemdescription as line_item_description,
        lineitemdescriptionmanual as line_item_description_manual,
        revenuetype as revenue_type,

        -- Booleans
        coalesce(line_item_description_manual ilike '%deposit%', false) as is_deposit,
        coalesce(ismainpaymentoption = '-1', false) as is_main_payment_option,

        -- Numerics
        qty as payslips_billed,
        amount as amount_local,

        -- Dates
        transyearmonth::date as transaction_month

    from union_seeds
    where transyearmonth is not null
)

select *
from final
