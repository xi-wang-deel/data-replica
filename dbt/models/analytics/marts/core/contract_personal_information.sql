--contract_personal_information.sql

{{
  config(
    materialized= 'view',
    unique_key = 'contract_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily']
  )
}}


with final as (

    select *

    from {{ ref('int_contract_personal_information' ) }}

)

select *
from final
