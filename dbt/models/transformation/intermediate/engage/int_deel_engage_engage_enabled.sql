-- int_deel_engage_engage_enabled

{{ config(
    materialized = 'table',
    schema = 'engage',
    unique_key = 'organization_id',
    tags = ['daily', 'engage']
) }}

with final as (
    select
        organization_id,
        min(case when is_deel_engage_enabled then reporting_date end) as engage_enabled_date,
        min(case when engage_career_status = 'activated' then reporting_date end) as career_reporting_date,
        min(case when engage_performance_status = 'activated' then reporting_date end) as performance_reporting_date,
        min(case when engage_learning_status = 'activated' then reporting_date end) as learning_reporting_date,
        min(case when engage_survey_status = 'activated' then reporting_date end) as survey_reporting_date
    from {{ ref('int_organization_engage_daily') }}
    group by organization_id

)

select
    organization_id,
    engage_enabled_date,
    career_reporting_date,
    performance_reporting_date,
    learning_reporting_date,
    survey_reporting_date
from final
