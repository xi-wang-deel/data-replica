{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revops",
    tags = ["hourly", "revenue"]
) }}

select
    user_id,
    region,
    sub_region,
    territory,
    segment,
    sales_leader,
    quota_cntry_l_1,
    quota_cntry_l_2,
    quota_mgr_l_1,
    quota_mgr_l_2,
    quota_mgr_l_3,
    manager,
    role,
    name,
    overassign,
    month,
    quota,
    overassign_quota,
    valid_from,
    valid_to
from {{ source('google_sheets', 'dim_sales_quotas') }}