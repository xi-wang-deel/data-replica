{% snapshot salary_insights_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'salary_insight_id',
    strategy = 'check',
    check_cols = 'all',
) }}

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

{% endsnapshot %}
