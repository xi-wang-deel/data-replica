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
    from {{ ref('stg_api__gainsight_success_plan_api_data') }}
),

final as (
    select sp.*
    from success_plan as sp
        left join success_plan_deletions as spd
            on sp.gsid = spd.success_plan_id
    where spd.success_plan_id is null -- filter out deletes from API data
)

select *
from final
