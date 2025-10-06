{{ config(
    tags = ["revenue"],
    enabled = false,
) }}

select
    dd.date_time,
    sqt.user_id,
    sqt.month,
    count(*) as cnt
from {{ ref('dim_date') }} as dd
left join {{ source('google_sheets_inhouse_ingestion', 'dim_sales_quotas') }} as sqt
    on dd.date_time >= sqt.valid_from and dd.date_time < sqt.valid_to
where sqt.user_id != 'Not Found'
group by 1,2,3
having cnt > 1
