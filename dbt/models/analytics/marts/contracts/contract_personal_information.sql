--contract_personal_information.sql

{{
  config(
    materialized= 'table',
    unique_key = 'contract_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['daily']
  )
}}


with final as (

    select *

    from {{ ref('int_contract_personal_information' ) }}

)

select *
from final
