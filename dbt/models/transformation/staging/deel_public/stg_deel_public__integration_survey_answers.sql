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
        created_at,
        updated_at,
        null as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'integration_survey_answers') }}
    where _fivetran_deleted = false
)

select *
from final
