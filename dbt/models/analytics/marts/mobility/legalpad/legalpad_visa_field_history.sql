-- legalpad_visa_field_history.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    tags = ['legalpad']
  )
}}

with final as (
    select
        case_history_record_id,
        sf_case_id,
        created_by_id,
        field,
        data_type,
        old_value,
        new_value,
        created_date
    from {{ ref('stg_salesforce_legalpad__casehistory') }}
)

select *
from final
