-- fact_org_integration_lifecycle_events.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['bi_daily']
) }}

with organization_activity_monthly as (

    select
        activity_month,
        organization_id,
        is_active,
        min(case when is_active then activity_month end) over (partition by organization_id) as first_active_month,
        max(case when is_active then activity_month end) over (partition by organization_id) as last_active_month
    from {{ ref('fact_integration_monthly_activity') }}
    where
        integration_built_by = 'deel'
        and is_active is not null
    qualify  -- keep rows where is_active true when there are multiple occurrences
        row_number() over (partition by organization_id, activity_month order by is_active desc) = 1

),

integration_info as (

    select
        activity_month,
        organization_id,
        array_agg(
            object_construct(
                'integration_name', integration_name,
                'integration_category', integration_category,
                'is_active', is_active,
                'integration_id', integration_id
            )
        ) as integration_details_array
    from {{ ref('fact_integration_monthly_activity') }}
    where is_active is not null
    group by 1, 2

),

-- row for month after last month of activity
churn as (

    select
        dateadd(month, 1, activity_month)::date as activity_month,
        organization_id,
        false as is_active,
        first_active_month,
        last_active_month
    from organization_activity_monthly
    where last_active_month = activity_month

),

unioned as (

    select *
    from organization_activity_monthly
    union
    select *
    from churn

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['unioned.activity_month', 'unioned.organization_id']) }} as pk,
        unioned.activity_month,
        unioned.organization_id,
        unioned.is_active,
        lag(unioned.is_active) over (partition by unioned.organization_id order by unioned.activity_month) as previous_month_is_active,
        case
            when unioned.first_active_month = unioned.activity_month then 'new'
            when not (unioned.is_active) and previous_month_is_active then 'churn'
            when unioned.is_active and not (previous_month_is_active) then 'reactivation'
            when unioned.is_active and previous_month_is_active then 'retention'
            when not (unioned.is_active) and not (previous_month_is_active) then 'inactive'
        end as lifecycle_status,
        unioned.first_active_month,
        unioned.last_active_month,
        coalesce(
            integration_info.integration_details_array,
            lag(integration_info.integration_details_array) over (partition by unioned.organization_id order by unioned.activity_month)
        ) as integration_details_array_filled,
        -- re-construct array with updated is_active status if the organization is inactive
        case
            when unioned.is_active = false
                then
                    array_construct(
                        object_construct(
                            'integration_name', integration_details_array_filled[0]['integration_name'],
                            'integration_category', integration_details_array_filled[0]['integration_category'],
                            'integration_id', integration_details_array_filled[0]['integration_id'],
                            'is_active', unioned.is_active
                        )
                    )
            else integration_details_array_filled
        end as activity_details
    from unioned
        left join integration_info
            on
                unioned.activity_month = integration_info.activity_month
                and unioned.organization_id = integration_info.organization_id

    -- including rows up the current month
    where unioned.activity_month <= date_trunc('month', current_date)::date

)

select * exclude (previous_month_is_active, integration_details_array_filled)
from final
