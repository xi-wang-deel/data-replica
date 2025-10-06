-- stg_gainsight_deel__survey_question.sql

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
        gsid as question_id,
        -- Strings
        title as question_title,
        type as survey_type,
        group_type as question_category
    from {{ source('gainsight_customer_success', 'survey_question') }}
    where
        _fivetran_deleted = false
)

select *
from final