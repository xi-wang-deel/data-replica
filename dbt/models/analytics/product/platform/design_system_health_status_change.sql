{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags", "jira"]
) }}

with status_data as (
select
    ifh.issue_id,
    ifh.time as health_status_change_date,
    fo.name as components_health,
    last_value(components_health) over (partition by ifh.issue_id,date_trunc(month,health_status_change_date) order by health_status_change_date) as latest_status_per_month
from
     {{ source('jira','issue_field_history') }} ifh
left join {{ source('jira','field_option') }} fo
        on fo.id::string = ifh.value::string
where
    lower(ifh.field_id) in ('customfield_12384')
    and ifh.value is not null
    and fo.name is not null
order by 1,2
)

select distinct
    issue_id,
    date_trunc(month,health_status_change_date) as observed_month,
    latest_status_per_month
from status_data
order by 1