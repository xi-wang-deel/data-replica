-- base_gainsight_deel__call_to_action.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with call_to_action as (
    select *
    from {{ source('gainsight_customer_success', 'call_to_action') }}
),

call_to_action_deletions as (
    select *
    from {{ ref('stg_api__gainsight_cta_api_data') }}
),

final as (
    select cta.*
    from call_to_action as cta
        left join call_to_action_deletions as ctad
            on cta.gsid = ctad.cta_id
    where ctad.cta_id is null -- filter out deletes from API data
)

select *
from final
