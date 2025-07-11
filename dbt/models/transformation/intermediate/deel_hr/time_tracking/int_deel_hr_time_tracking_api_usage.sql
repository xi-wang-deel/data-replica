-- int_deel_hr_time_tracking_api_usage

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['daily']
) }}

with time_attendance_shifts as (

    select
        created_at::date as reporting_date,
        organization_id::varchar as organization_id,
        source,
        count(distinct shift_id) as shift_entries

    from {{ ref('stg_deel_time_and_attendance__shifts') }}
    where source = 'OPEN_API'
    group by reporting_date, organization_id, source
),

active_orgs as (

    select
        organization_id,
        reporting_date
    from {{ ref('int_pdh_daily_organization_spine') }}
    where total_contracts_active > 0
),

api_usage as (

    select
        requested_at::date as reporting_date,
        organization_id,
        base_url as api_base_url,
        count(request_id) as count_api_requests,
        sum(iff(is_success = false, 1, 0)) as failed_api_requests

    from {{ ref('int_api_logs_unioned') }}
    where
        base_url = '/rest/v2/time_tracking'
        and status_code not between 400 and 499 -- Exclude client errors
    group by reporting_date, organization_id, base_url
),

joined as (

    select
        tas.organization_id,
        tas.reporting_date,
        tas.shift_entries,
        api.api_base_url,
        api.count_api_requests,
        api.failed_api_requests

    from time_attendance_shifts as tas
        inner join active_orgs as orgs
            on
                tas.organization_id = orgs.organization_id
                and tas.reporting_date = orgs.reporting_date
        inner join api_usage as api
            on
                tas.organization_id = api.organization_id
                and tas.reporting_date = api.reporting_date

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'reporting_date']) }} as unique_key,
        *

    from joined
)

select * from final
