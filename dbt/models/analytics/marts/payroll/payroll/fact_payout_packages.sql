-- fact_payout_packages.sql

{{ config(
    materialized = 'table',
    unique_key = 'payout_package_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        payout_package_id,
        payroll_event_id,
        legal_entity_id,
        s3_file_id,

        -- Strings
        original_file_s3_key,
        name,
        legal_entity_name,
        country,
        currency,
        payout_type,
        status,
        creation_reasons,
        creation_reasons_description,
        payer_type,
        informational_status,

        -- Numerics
        number_of_payout_requests,
        amount,

        -- Booleans
        is_completed,
        is_ocp,
        has_been_updated,
        is_automated_flow,
        is_manual_payout_package,
        is_concerned_by_fx_contracts,

        -- Dates
        due_date,

        -- Timestamps
        created_at,
        updated_at,
        deleted_at

    from {{ ref('stg_deel_employment__payout_packages') }}
)

select *
from final
