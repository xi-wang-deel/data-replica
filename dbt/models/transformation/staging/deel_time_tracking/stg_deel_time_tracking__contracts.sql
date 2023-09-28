-- stg_deel_time_tracking__contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_time_tracking',
    tags = ['hourly']
  )
}}

with final as (
		        select
		            -- IDs
                     id as internal_contract_id,
                     contract_id as contract_oid,
                     employee_contract_id,
                     legal_entity_id,
                     icp_id,
                     schedule_id,
                     rate_policy_id,
		            -- Strings
                     contract_type,
                     country as contract_country,
		            -- Numerics
                     hourly_rate as contract_hourly_rate,
		            -- Booleans
                     is_hourly
		        from
		            {{ source('deel_time_tracking', 'contracts') }}
                where _fivetran_deleted = false
)

select *
from final


