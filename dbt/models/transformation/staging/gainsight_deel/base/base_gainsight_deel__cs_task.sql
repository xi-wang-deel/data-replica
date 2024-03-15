-- base_gainsight_deel__cs_task.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with task as (
    select *
    from {{ source('gainsight_customer_success', 'cs_task') }}
),

task_deletions as (
    select *
    from {{ ref('stg_api__gainsight_task_api_data') }}
),

final as (
    select t.*
    from task as t
        left join task_deletions as td
            on t.gsid = td.task_id
    where td.task_id is null -- filter out deletes from API data
)

select *
from final
