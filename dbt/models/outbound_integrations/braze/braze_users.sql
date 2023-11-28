-- braze_users.sql

{{ config(
    materialized = 'incremental',
    unique_key = 'user_email_name_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily']
) }}

{% set properties = [
    'profile_type', 'is_eligible_for_advance', 'role', 'poc_last_name', 'salesforce_account_name',
    'company_size',  'company_segment', 'cs_customer_tier', 'owned_entities', 'max_stage_name',
    'main_poc_contact_email', 'max_num_eors_by_country', 'num_eors_last_30_days', 'has_had_timeoff_request',
    'has_used_workflows', 'deel_hr_enabled', 'has_active_eor', 'first_contractor_start_date',
    'first_shield_contractor_start_date', 'num_active_contracts'] %}

-- Get all rows for the last updated_at timestamp; those are the updated user+org combos we should send to Braze
with users_organizations as (
    select *
    from {{ ref('braze_users_organizations') }}
    {% if is_incremental() %}
        where updated_at > (select max(this.internally_updated_at) from {{ this }} as this)
    {% endif %}
),

-- For all changed users, we loop through all their properties, and add their new values for any that have changed
-- (unchanged properties will have NULL values, which means they will not be included in the 'properties' object in the
-- final step)
changed_columns as (
    select
        user_id,
        email,
        first_name,
        profile_id,
        organization_id,
        {% for property in properties %}
            case
                when {{ property }}_changed
                    then {{ property }}
            end as {{ property }}
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %},
        updated_at as internally_updated_at
    from users_organizations
    where properties_changed
),

properties_aggregated as (
    select
        user_id,
        email,
        first_name,
        array_agg(
            object_delete(object_construct(*), 'USER_ID', 'EMAIL', 'FIRST_NAME', 'INTERNALLY_UPDATED_AT')
        ) as payload,
        internally_updated_at
    from changed_columns
    group by 1, 2, 3, 5
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['user_id', 'email', 'first_name']) }} as user_email_name_id,
        *,
        current_timestamp as updated_at
    from properties_aggregated
)

select * from final
