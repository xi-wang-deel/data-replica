-- fact_peo_contract_changelog.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'peo',
    unique_key = 'deel_contract_id',
    tags = ['hourly'],
  )
}}

with final as (

    select
        unique_key,
        contract_id,
        field_changed,
        previous_prism_contract_status,
        new_prism_contract_status,
        previous_first_name,
        new_first_name,
        previous_last_name,
        new_last_name,
        previous_job_title,
        new_job_title,
        previous_address,
        new_address,
        previous_state,
        new_state,
        updated_at
    from {{ ref('int_peo_contract_changelog') }}

)

select *
from final
