-- int_organization_api_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['daily', 'core'],
    enabled = false,
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
),

api_usage_by_org_by_day as ( -- define KPIs for api usage by day
    select
        requested_at::date as date,
        coalesce(organization_id::text, 'no_organization_attributed') as organization_id,
        'connectivity' as business_unit,
        count(request_id) as api_calls_requested,
        listagg(distinct resource, ', ') as daily_api_resource_list
    from {{ ref('int_datadog_external_api_logs') }}
    group by 1, 2, 3
),

final as ( -- combine API KPIs and date spine
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'api.organization_id', 'api.business_unit']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        api.organization_id,
        api.business_unit,
        api.api_calls_requested,
        api.daily_api_resource_list
    from
        date_base as d
        left join api_usage_by_org_by_day as api
            on d.date = api.date
            -- joining on created date so we have a record per day where organization has api usage
)

select *
from final
