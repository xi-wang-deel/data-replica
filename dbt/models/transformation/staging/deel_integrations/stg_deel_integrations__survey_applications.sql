-- stg_deel_integrations__survey_applications.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_integrations',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        id as survey_application_id,

        name as application_name,
        category as application_category,

        tier as application_tier,

        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_integrations', 'survey_applications') }}
    where _fivetran_deleted = false
)

select *
from final
