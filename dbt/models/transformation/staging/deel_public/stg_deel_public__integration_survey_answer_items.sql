-- stg_deel_public__integration_survey_answer_items.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as answer_item_id,
        integration_survey_answer_id as answer_id,
        category_value,
        selected_option_value,
        selected_option_free_text,
        created_at::timestamp_tz as created_at,
        null as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'integration_survey_answer_items') }}
    where "_meta/op" != 'd'
)

select *
from final
