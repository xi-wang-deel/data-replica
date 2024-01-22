-- golden_deel_history.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['daily', 'product'],
) }}

with versions as (
    select
        *,
        coalesce(lead(version_date, 1) over (order by version_date), current_timestamp) as version_end_date
    from {{ ref('inc_versions_golden_deel_history') }}
),

-- Only keep records computed between valid version dates
final as (
    select distinct hist.*
    from {{ ref('int_golden_deel_history') }} as hist
        cross join versions as ver
    where
        ver.is_valid
        and hist.observed_at between ver.version_date and ver.version_end_date
    -- Only keep the most recent record per day
    qualify row_number() over (partition by hist.organization_id, hist.observed_at::date order by hist.observed_at desc) = 1
)

select *
from final
