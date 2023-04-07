select
    dd.date_time,
    sqt.user_id,
    sqt.region,
    sqt.sub_region,
    sqt.territory,
    sqt.segment,
    sqt.sales_leader,
    sqt.quota_cntry_l_1,
    sqt.quota_cntry_l_2,
    sqt.quota_mgr_l_1,
    sqt.quota_mgr_l_2,
    sqt.quota_mgr_l_3,
    sqt.manager,
    sqt.role,
    sqt.name,
    sqt.overassign,
    sqt.month,
    count(*) as cnt
from TRANSFORMATION.DBT.DIM_DATE as dd
left join raw.GOOGLE_SHEETS.DIM_SALES_QUOTAS as sqt
    on dd.date_time >= sqt.valid_from and dd.date_time < sqt.valid_to
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17
having cnt > 1;


select
    dd.date_time,
    sqt.user_id,
    sqt.month,
    count(*) as cnt
from TRANSFORMATION.DBT.DIM_DATE as dd
left join raw.GOOGLE_SHEETS.DIM_SALES_QUOTAS as sqt
    on dd.date_time >= sqt.valid_from and dd.date_time < sqt.valid_to
where sqt.user_id != 'Not Found'
group by 1,2,3
having cnt > 1