-- int_activity_timeline_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with gainsight_activity_timeline as ( -- activity timelines occur on a given data, so there is no need for a data spine at this time
    select *
    from {{ ref('int_gainsight_activity_timeline') }}
),

gainsight_activities as ( -- Define CS key activity metrics
    select
        activity_date as date,
        activity_date,
        activity_timeline_id,
        organization_id,
        sf_owner_id,
        owner_email,
        type_name,
        reporting_category,
        reporting_category = 'Business Review' and type_name = 'Client Business Review' as is_act_client_business_reviews,
        type_name = 'Meeting' as is_act_meetings,
        created_date
    from gainsight_activity_timeline
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date', 'activity_timeline_id']) }} as unique_key,
        date,
        activity_timeline_id,
        organization_id,
        sf_owner_id,
        owner_email,
        type_name,
        reporting_category,
        is_act_client_business_reviews,
        is_act_meetings,
        created_date,
        activity_date
    from gainsight_activities
)

select *
from final
