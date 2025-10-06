-- dim_deel_it_organization_status_periods

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

-- =============================================================================
-- CONFIGURATION: Add/remove columns to track for status changes
-- =============================================================================
-- Only include columns that represent business statuses to track over time
-- The model will automatically detect changes and create new SCD2 periods

{% set columns_to_track = [
    'daily_migration_status',
    'organization_tier'
] %}

with daily_status_data as (
    select
        unique_key,
        organization_id,
        organization_uuid,
        daily_date,
        organization_created_date,
        deel_organization_id,
        deel_it_activated_at,
        daily_migration_status,
        is_deel_it_enabled,
        first_terms_and_conditions_name,
        latest_terms_and_conditions_name,
        contract_id,
        contract_created_date,
        contract_start_date,
        contract_end_date,
        organization_status,
        monthly_seat_price_amount,
        paid_seats,
        contract_term,
        organization_tier
    from {{ ref('int_deel_it_organization_daily_status') }}
),

status_changes as (
    -- Create lag and lead columns for each tracked field
    select
        *,
        {%- for column in columns_to_track %}
            coalesce(lag({{ column }}) over (
                partition by organization_id order by daily_date
            ), 'missing_value') as lag_{{ column }}
            {%- if not loop.last %},{% endif %}
        {%- endfor %}
    from daily_status_data
),

change_dates as (
    -- Keep dates with status changes or organization creation
    select *
    from status_changes
    where
        -- Check if any tracked column changed from previous value
        {%- for column in columns_to_track %}
            {{ column }} != lag_{{ column }}
            {%- if not loop.last %} or {% endif %}
        {%- endfor %}
),

scd2_periods as (
    -- Create validity periods with start/end dates
    select
        unique_key,
        organization_id,
        organization_uuid,
        daily_date as valid_from,
        lead(daily_date) over (
            partition by organization_id
            order by daily_date
        ) as valid_to,
        organization_created_date,
        deel_organization_id,
        deel_it_activated_at,
        daily_migration_status,
        is_deel_it_enabled,
        first_terms_and_conditions_name,
        latest_terms_and_conditions_name,
        contract_id,
        contract_created_date,
        contract_start_date,
        contract_end_date,
        organization_status,
        monthly_seat_price_amount,
        paid_seats,
        contract_term,
        organization_tier
    from change_dates
),

final as (
    select
        unique_key,
        organization_id,
        organization_uuid,
        valid_from,
        valid_to,
        coalesce(valid_to is null, false) as is_current,
        organization_created_date,
        deel_organization_id,
        deel_it_activated_at,
        daily_migration_status,
        is_deel_it_enabled,
        first_terms_and_conditions_name,
        latest_terms_and_conditions_name,
        contract_id,
        contract_created_date,
        contract_start_date,
        contract_end_date,
        organization_status,
        monthly_seat_price_amount,
        paid_seats,
        contract_term,
        organization_tier
    from scd2_periods
)

select * from final
