-- braze_users.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily']
) }}

{% set profile_properties = ['first_name', 'last_name', 'role', 'profile_type', 'is_eligible_for_advance'] %}

{% set organization_properties = [
    'salesforce_account_name', 'company_size',  'company_segment', 'cs_customer_tier', 'owned_entities',
    'max_stage_name', 'main_poc_contact_email', 'max_num_eors_by_country', 'num_eors_last_30_days',
    'has_had_timeoff_request', 'has_used_workflows', 'deel_hr_enabled', 'has_active_eor', 'first_contractor_start_date',
    'first_shield_contractor_start_date', 'num_active_contracts'] %}

-- Get all rows for the last updated_at timestamp; those are the updated user+org combos we should send to Braze
with users_organizations as (
    select *
    from {{ ref('braze_users_organizations') }}
    where updated_at is not null
    qualify rank() over (order by updated_at desc) = 1
),

new_users as (
    select
        user_id,
        email,
        profile_id,
        case
            when is_main_poc
                then organization_id
        end as organization_id,
        {% for property in profile_properties %}
            {{ property }}
            {% if not loop.last or is_main_poc %}
                ,
            {% endif %}
        {% endfor %}
        {% if is_main_poc %}
            {% for property in organization_properties %}
                {{ property }}
                {% if not loop.last %}
                    ,
                {% endif %}
            {% endfor %}
        {% endif %}
    from users_organizations
    where is_new
),

-- For all changed users, we loop through all their properties, and add their new values for any that have changed
-- (unchanged properties will have NULL values, which means they will not be included in the 'properties' object in the
-- final step)
changed_columns as (
    select
        user_id,
        email,
        profile_id,
        case
            when is_main_poc
                then organization_id
        end as organization_id,
        {% for property in profile_properties %}
            case
                when {{ property }}_changed
                    then {{ property }}
            end as {{ property }}
            {% if not loop.last or is_main_poc %}
                ,
            {% endif %}
        {% endfor %}
        {% if is_main_poc %}
            {% for property in organization_properties %}
                case
                    when
                        {{ property }}_changed
                        then {{ property }}
                end as {{ property }}
                {% if not loop.last %}
                    ,
                {% endif %}
            {% endfor %}
        {% endif %}
    from users_organizations
    where properties_changed
),

new_users_aggregated as (
    select
        user_id,
        email,
        to_json(
            object_construct(
                'profile_orgs',
                array_agg(
                    object_delete(object_construct(*), 'USER_ID', 'EMAIL')
                )
            )
        ) as profile_orgs
    from new_users
    group by 1, 2
),

changed_properties_aggregated as (
    select
        user_id as external_id,
        email,
        to_json(
            object_construct(
                '_merge_objects', 'true',
                'profile_orgs',
                object_construct(
                    '$update',
                    array_agg(
                        object_delete(object_construct(*), 'USER_ID', 'EMAIL')
                    )
                )
            )
        ) as payload
    from changed_columns
    group by 1, 2
),

unioned as (
    select * from new_users_aggregated
    union
    select * from changed_properties_aggregated
),

final as (
    select
        *,
        current_timestamp as updated_at
    from unioned
)

select * from final
