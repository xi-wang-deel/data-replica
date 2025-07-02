-- stg_gainsight_deel__survey_participant.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with final as (
    select
        -- IDs
        gsid as participant_id,
        association_id as success_plan_gs_id
    from {{ source('gainsight_customer_success', 'survey_participant') }}
    where
        _fivetran_deleted = false
)

select *
from final