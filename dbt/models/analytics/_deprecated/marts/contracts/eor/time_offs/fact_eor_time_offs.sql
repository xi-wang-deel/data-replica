-- fact_eor_time_offs.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor'],
    enabled = False
) }}

with final as (
    select
        eor_time_off_id,
        eor_contract_id,
        contract_id,
        requester_profile_id,
        reviewer_profile_id,
        start_date,
        end_date,
        status,
        type,
        description,
        days_used_start_year,
        days_used_end_year,
        reason,
        denial_reason,
        is_start_date_half_day,
        is_end_date_half_day,
        requested_at,
        requester,
        reviewed_at,
        reviewer,
        days_used,
        created_at,
        updated_at
    from {{ ref('stg_deel_public__eor_time_offs') }}
)

select *
from final
