-- fact_poa_verifications.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        -- IDs
        poa_verification_id,
        profile_id,

        -- Strings
        status,
        array_to_string(rejection_reasons, ', ') as rejection_reasons,
        rejection_comment,
        verifier_error,
        billing_address['country']::varchar as billing_country,
        billing_address['state']::varchar as billing_state,

        -- Numerics

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        iff(status in ('approved', 'rejected'), updated_at, null) as completed_at,
        -- Booleans

        -- Semi-structured data
        personal_info,
        billing_address,
        case
            when datediff('day', created_at, current_date()) > 30 then '30 days +'
            else to_char(created_at, 'yyyy-mm-dd')
        end as created_date_category --Column for back-office cleanliness dashboard
    from {{ ref('stg_deel_public__proof_of_address_verifications') }}
)

select *
from final
