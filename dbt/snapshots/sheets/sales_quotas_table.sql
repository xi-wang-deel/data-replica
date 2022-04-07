{% snapshot sales_quotas_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'dbt_revenue',
    unique_key = 'row_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    _row as row_id,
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

{% endsnapshot %}