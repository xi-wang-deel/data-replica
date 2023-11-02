-- braze_users.sql

{{ config(
    materialized = 'incremental',
    unique_key = 'user_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily']
) }}


with roles as (
    select
        profile_id,
        organization_id,
        role
    from {{ ref('stg_deel_public__organization_profiles') }}
),

profiles as (
    select
        user_id,
        email,
        first_name,
        profile_id,
        profile_type,
        is_eligible_for_advance,
        is_unsubscribed
    from {{ ref('dim_profile') }}
),

all_orgs as (
    select
        profiles.user_id,
        min(profiles.email) as email,
        min(profiles.first_name) as first_name,
        array_agg(
            object_construct(
                'profile_id', profiles.profile_id,
                'organization_id', roles.organization_id,
                'organization_role', roles.role,
                'profile_type', profiles.profile_type,
                'is_eligible_for_advance', profiles.is_eligible_for_advance,
                'is_unsubscribed', profiles.is_unsubscribed
            )
        )
        within group (
            order by
                profiles.profile_id,
                roles.organization_id,
                roles.role,
                profiles.profile_type,
                profiles.is_eligible_for_advance,
                profiles.is_unsubscribed
        ) as profile_orgs
    from
        profiles
        left join roles
            on profiles.profile_id = roles.profile_id
    group by 1
),

with_key as (
    select
        *,
        {{ dbt_utils.surrogate_key([
            'email',
            'first_name',
            'profile_orgs'
        ]) }} as properties_key
    from all_orgs
),

final as (
    {% if is_incremental() %}
        select
            with_key.*,
            case
                when with_key.properties_key = oldie.properties_key
                    then oldie.updated_at
                else current_timestamp
            end as updated_at
        from
            with_key
            left join {{ this }} as oldie
                on with_key.user_id = oldie.user_id

    {% else %}
        select
            *,
            current_timestamp as updated_at
        from
            with_key
    {% endif %}
)

select * from final
