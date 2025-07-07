{{ config(
    tags = ["revenue"]
) }}

select
    dd.date_time,
    sqt.user_id,
    sqt.region,
    sqt.sub_region,
    sqt.territory,
    sqt.segment,
    sqt.sales_leader,
    sqt.quota_cntry_l1 as quota_cntry_l_1,
    sqt.quota_cntry_l2 as quota_cntry_l_2,
    sqt.quota_mgr_l1 as quota_mgr_l_1,
    sqt.quota_mgr_l2 as quota_mgr_l_2,
    sqt.quota_mgr_l3 as quota_mgr_l_3,
    sqt.manager,
    sqt.role,
    sqt.name,
    -- sqt.overassign,
    sqt.month,
    count(*) as cnt
from {{ ref('dim_date') }} as dd
left join {{ source('google_sheets_inhouse_ingestion', 'dim_sales_quotas') }} as sqt
    on dd.date_time >= sqt.valid_from and dd.date_time < sqt.valid_to
where 1=0 -- TODO: Kevyn to fix with revops
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16
having cnt > 1
