-- stg_payspace_s3__revenue_line_stats.sql

{{
  config(
    materialized = 'table',
    schema = 'payspace_s3',
    unique_key = 'unique_key',
    tags = ['daily']
  )
}}

with last_sync as (
    select
        date_trunc('month', transyearmonth::date) as month,
        max(_ingested_at) as last_ingested
    from {{ source('payspace_s3', 'revenue_line_stats') }}
    group by 1
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['r.companygroupid', 'r.companyid', 'r.transyearmonth', 'r.lineitemdescription',
            'r.lineitemdescriptionmanual']) }} as unique_key,
        case
            when r.companygroupid = '-' then null
            else round(r.companygroupid)
        end as payspace_organization_id,
        r.companyid as payspace_entity_id,

        -- Strings
        r.companyname as payspace_entity_name,
        r.lineitemdescription as line_item_description,
        r.lineitemdescriptionmanual as line_item_description_manual,
        r.revenuetype as revenue_type,

        -- Booleans
        coalesce(line_item_description_manual ilike '%deposit%', false) as is_deposit,
        coalesce(r.ismainpaymentoption = '-1', false) as is_main_payment_option,

        -- Numerics
        r.qty as payslips_billed,
        r.amount::float as amount_local,

        -- Dates
        r.transyearmonth::date as transaction_month,
        r._ingested_at as ingested_at

    from {{ source('payspace_s3', 'revenue_line_stats') }} as r
        left join
            last_sync as ls
            on
                ls.month = transaction_month
                and r._ingested_at = ls.last_ingested
    where
        r.transyearmonth is not null
        --if we have more than one ingestion by month, we are gonna pick up the most recent one.
        --This can happens when we have bugs on payspace and we need to resync the ingestion
        and ls.month is not null
)

select *
from final
