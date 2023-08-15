-- fact_edd2_screenings.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
   tags = ['hourly', 'transform']
) }}

with final as (
    select
        screening_id,
        profile_id,
        status,
        is_active,
        full_name,
        linkedin_url,
        client_contractor_relationship,
        website_url,
        operation_type,
        comment,
        created_at,
        updated_at,
        certificate_of_good_standing_file_id,
        tinorein_file_id,
        additional_file_id,
        bank_account_file_id,
        incorporation_document_file_id,
        governmentid_file_id
    from
        {{ ref('stg_deel_public__edd2_screenings') }}
    where is_active = true
)

select *
from final
