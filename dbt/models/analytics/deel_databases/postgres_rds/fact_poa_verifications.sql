-- fact_poa_verifications.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'transform']
) }}

with final as (
    select
        poa_verification_id,
        profile_id,
        status,
        rejection_reason,
        personal_info,
        billing_address,
        created_at,
        updated_at,
        case
            when datediff('day', created_at,current_date()) > 30 then ' 30 days +'
            else to_char(created_at, 'yyyy-mm-dd')
        end as created_date_category --Column for back-office cleanliness dashboard
    from {{ ref('stg_deel_public__proof_of_address_verifications') }}
)

select *
from final
