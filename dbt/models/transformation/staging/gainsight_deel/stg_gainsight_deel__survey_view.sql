-- stg_gainsight_deel__survey_view.sql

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
        gsid as survey_id,
        -- Strings
        title,
        name
    from {{ source('gainsight_customer_success', 'survey_view') }}
    where
        _fivetran_deleted = false
)

select *
from final