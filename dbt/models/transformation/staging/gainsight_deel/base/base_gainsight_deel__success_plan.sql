-- base_gainsight_deel__success_plan.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with success_plan as (
    select *
    from {{ source('gainsight_customer_success', 'success_plan') }}
),

success_plan_deletions as (
    select *
    from {{ source('api', 'gainsight_successplan_api_data') }}
),

final as (
    select
        sp.*,
        try_to_number(sp.monday_item_id_gc) as monday_item_id_gc
    from success_plan as sp
        left join success_plan_deletions as spd
            on sp.gsid = spd.gsid
    -- filter out deletes from API data
    where
        spd.gsid is null
        and (monday_item_id_gc != 'N/A' or monday_item_id_gc is null)
)

select *
from final
