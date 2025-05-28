-- int_optimizely_experiments

{{ config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
) }}

with events as (  -- Normalize events with either client or worker profile UUIDs into separate rows
    -- Only one profile_uuid will be populated per row

    select
        client_profile_uuid::string as profile_uuid,
        optimizely_experiment_id,
        optimizely_variation_id,
        optimizely_experiment_name,
        optimizely_variation_name,
        event_at
    from {{ ref('int_amplitude_events') }}
    where
        optimizely_experiment_id is not null
        and is_deel_internal is distinct from true  -- exclude internal users
        and client_profile_uuid is not null  -- exclude events with no profile

    union all

    select
        employee_profile_uuid::string as profile_uuid,
        optimizely_experiment_id,
        optimizely_variation_id,
        optimizely_experiment_name,
        optimizely_variation_name,
        event_at
    from {{ ref('int_amplitude_events') }}
    where
        optimizely_experiment_id is not null
        and is_deel_internal is distinct from true  -- exclude internal users
        and employee_profile_uuid is not null  -- exclude events with no profile

),

profiles as (

    select
        profile_uuid,
        profile_id,
        profile_category
    from {{ ref('int_profile') }}

),

dedupped as (

    select
        {{ dbt_utils.generate_surrogate_key(['events.optimizely_experiment_id', 'events.optimizely_variation_id', 'profiles.profile_id']) }}
            as unique_key,
        events.optimizely_experiment_id,
        events.optimizely_variation_id,
        profiles.profile_id,
        profiles.profile_uuid,

        profiles.profile_category,
        events.optimizely_experiment_name,
        events.optimizely_variation_name,
        events.event_at as experiment_entry_at
    from events
        inner join profiles
            on events.profile_uuid = profiles.profile_uuid
    qualify row_number() over (partition by unique_key order by experiment_entry_at) = 1  -- keep earliest experiment entry per profile + experiment + variation

),

final as (

    select *
    from dedupped
    qualify count(distinct optimizely_variation_id) over (
        partition by profile_id, optimizely_experiment_id
    ) = 1  -- exclude profiles with multiple variations in same experiment

)

select *
from final
