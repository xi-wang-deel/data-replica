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
            end as {{ property }},
        {% endfor %}
        {% for property in organization_properties %}
            case
                when
                    {{ property }}_changed
                    and is_main_poc
                    then {{ property }}
            end as {{ property }}
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from users_organizations
    where properties_changed
),

properties_aggregated as (
    select
        user_id,
        email,
        array_agg(
            object_delete(object_construct(*), 'USER_ID', 'EMAIL')
        ) as profile_orgs
    from changed_columns
    group by 1, 2
),

final as (
    select
        user_id::varchar as external_id,
        email,
        object_construct(
            'profile_orgs', profile_orgs
        )::varchar as payload,
        current_timestamp as updated_at
    from properties_aggregated
)

select * from final
