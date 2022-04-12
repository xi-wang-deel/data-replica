{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
   tags = ["hourly", "transform"]
) }}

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
    {{ ref('edd2_screenings_snapshot') }}
where dbt_valid_to is null
    and _fivetran_deleted = false
    and is_active = true