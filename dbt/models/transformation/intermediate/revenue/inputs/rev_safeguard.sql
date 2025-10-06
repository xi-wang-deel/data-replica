-- rev_safeguard.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}


with input_source as (
    select * from {{ source('google_sheets_inhouse_ingestion', 'historic_safeguard_revenues') }}

    union all

    select * from {{ source('google_sheets_inhouse_ingestion', 'rpt_safeguard_revenues') }}
),

source_with_date_transform as (
    --splitting year and month from date
    select
        split_part(month, '/', 1) as year_number,
        try_to_number(split_part(month, '/', 2)) as month_number,
        case when total_usd = '-' then 0 else replace(total_usd, ',', '')::float end as total_standard_usd,
        month,
        total_usd,
        client,
        country,
        revenue_stream,
        billing_country
    from input_source
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key([
            'r.revenue_stream_id', 'i.month', 'i.total_usd', 'i.client', 'i.country', 'i.billing_country']) }} as unique_key,
        null as line_item_id,
        null as transaction_id,
        null as invoice_id,
        null as contract_id,
        mod(abs(hash(i.client)), 1000000) + 2000000 as organization_id,
        --range between 2M-3M
        r.revenue_stream_id,

        -- Strings
        'USD' as currency,
        i.revenue_stream as line_item_type,
        null as invoice_status,
        null as payment_method,
        i.client,
        i.country as payroll_country,
        i.billing_country,

        -- Numbers
        1 as fx_rate,
        i.total_standard_usd as amount_in_local_currency,
        i.total_standard_usd as revenue_in_usd,

        -- Timestamps
        --The original input comes in the format 'YYYY-MMM' where the 13th month should be allocated in december,
        --This logic transforms to date format and automatically allocate the 13th month in december
        to_date(
            i.year_number || '-'
            || lpad(
                case
                    when i.month_number between 1 and 12 then i.month_number::text
                    else '12'
                end,
                2, '0'
            ) || '-01'
        ) as revenue_date,
        revenue_date as sales_revenue_date

    from source_with_date_transform as i
        left join {{ ref('safeguard_revenue_mapping') }} as r
            on i.revenue_stream = r.line_item
)

select * from final
