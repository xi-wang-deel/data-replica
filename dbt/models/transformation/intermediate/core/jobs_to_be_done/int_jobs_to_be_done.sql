-- int_jobs_to_be_done.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'jobs_to_be_done', 'weekly_full_refresh'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date'],
) }}


{% if is_incremental() %}
with max_reporting_dates as (
    select
        job_name,
        max(reporting_date) as max_reporting_date
    from {{ this }}
    group by job_name
),
{% else %}
with
{% endif %}
unioned as (
    select
        a.unique_key,
        a.user_uuid,
        a.job_name,
        a.reporting_date,
        a.start_time,
        a.end_time,
        a.time_seconds_to_completion,
        a.time_minutes_to_completion,
        a.is_completed
    from {{ ref('int_jtbd_amplitude') }} as a
    {% if is_incremental() %}
            left join max_reporting_dates as mrd
                on mrd.job_name = a.job_name
        where a.reporting_date >= coalesce(mrd.max_reporting_date, '2025-01-01')
    {% endif %}

    -- union all
    -- select statements from another source
)

select *
from unioned
