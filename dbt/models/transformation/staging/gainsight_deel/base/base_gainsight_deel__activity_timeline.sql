-- base_gainsight_deel__activity_timeline.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with activity_timeline as (
    select *
    from {{ source('gainsight_customer_success', 'activity_timeline') }}
),

activity_timeline_deletions as (
    select *
    from {{ source('api', 'gainsight_activity_api_data') }}
),

final as (
    select at.*
    from activity_timeline as at
        left join activity_timeline_deletions as atd
            on at.gsid = atd.activityid
    where atd.activityid is null -- filter out deletes from API data
)

select *
from final
