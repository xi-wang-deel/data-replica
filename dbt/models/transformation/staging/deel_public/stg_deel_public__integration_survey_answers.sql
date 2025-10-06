-- stg_deel_public__integration_survey_answers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as answer_id,
        answered_by_id,
        organization_id,
        skipped,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        null as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'integration_survey_answers') }}
    where "_meta/op" != 'd'
)

select *
from final
