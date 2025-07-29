-- int_mobility_feature_adoption_profiles

{{ 
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'mobility',
    tags = ['daily', 'mobility']
  ) 
}}

with feature_adoption as (
    select
        reporting_date,
        event_name,
        process_id
    from {{ ref('int_mobility_feature_adoption') }}
),

activity_events as (
    select
        activity_event_id,
        lower(resource || '_' || action) as event_name,
        created_at::date as reporting_date,
        process_id,
        external_profile_id
    from {{ ref('int_mobility_activity_events') }}
),

profile_details as (
    select
        profile_uuid,
        signature as profile_name
    from {{ ref('stg_deel_public__profile') }}
),

joined as (
    select
        fa.*,
        ae.activity_event_id,
        ae.external_profile_id,
        pd.profile_name

    from feature_adoption as fa
        inner join activity_events as ae
            on
                fa.reporting_date = ae.reporting_date
                and fa.event_name = ae.event_name
                and fa.process_id = ae.process_id
        inner join profile_details as pd
            on ae.external_profile_id = pd.profile_uuid

),

final as (
    select
        activity_event_id,
        reporting_date,
        event_name,
        process_id,
        profile_name
    from joined
)

select * from final
