-- stg_payspace_s3__revenue_line_stats.sql

{{
  config(
    materialized = 'table',
    schema = 'payspace_s3',
    unique_key = 'unique_key',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['companygroupid', 'companyid', 'transyearmonth', 'lineitemdescription',
            'lineitemdescriptionmanual']) }} as unique_key,
        case
            when companygroupid = '-' then null
            else round(companygroupid)
        end as payspace_organization_id,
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
        amount::float as amount_local,

        -- Dates
        transyearmonth::date as transaction_month

    from {{ source('payspace_s3', 'revenue_line_stats') }}
    where transyearmonth is not null
    qualify row_number() over (partition by unique_key order by transaction_month desc) = 1
)

select *

from final
