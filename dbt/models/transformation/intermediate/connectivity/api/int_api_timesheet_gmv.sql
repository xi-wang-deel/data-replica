-- int_api_timesheet_gmv.sql
{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

with requests as ( -- timesheets requests

    select
        request_id,
        organization_id,
        resource_id as hourly_report_id,  -- can be number or uuid
        contract_oid,
        resource as api_resource,
        api_version,
        api_service,
        request_type,
        raw_endpoint as api_endpoint,
        resource_quantity as timesheet_hours,
        requested_at
    from {{ ref('int_api_logs_unioned') }}
    where
        is_success = true
        and method = 'post'
        and api_resource = 'timesheets'
        and hourly_report_id is not null

),

timesheets as (

    select
        hourly_report_id,
        hourly_report_uuid,
        status,
        amount as timesheet_hours,
        total_usd as gmv_usd
    from {{ ref('int_hourly_report') }}
    where
        status != 'declined'
        and type = 'work'

),

timesheet_gmv_numeric_id as (  -- handle numeric hourly_report_id

    select
        requests.*,
        timesheets.gmv_usd
    from requests
        left join timesheets
            on requests.hourly_report_id = timesheets.hourly_report_id
    where length(requests.hourly_report_id) != 36

),

timesheet_gmv_uuid as (  -- handle UUID hourly_report_id

    select               -- noqa
        requests.*,
        timesheets.gmv_usd
    from requests
        left join timesheets
            on requests.hourly_report_id = timesheets.hourly_report_uuid
    where length(requests.hourly_report_id) = 36

),

final as (

    select *
    from timesheet_gmv_numeric_id
    union all
    select *
    from timesheet_gmv_uuid

)

select *
from final
