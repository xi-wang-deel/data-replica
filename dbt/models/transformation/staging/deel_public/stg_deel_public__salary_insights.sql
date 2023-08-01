-- stg_deel_public__salary_insights.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as salary_insight_id,
        jobtitle as job_title,
        jobtitlefuzzy as job_title_fuzzy,
        senioritylevel as seniority_level,
        seniorityid as seniority_id,
        country,
        currency,
        confidence,
        d1,
        median,
        d9,
        histogram,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'salaryinsights') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
