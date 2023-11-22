--all_contracts_activity.sql
{{
  config(
    materialized= 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        unique_key,
        date,
        is_month_last_day_or_now,
        contract_oid,
        contract_id,
        client_profile_id,
        client_legal_entity_id,
        contractor_profile_id,
        organization_id,
        is_shielded,
        is_internal,
        contract_type_main,
        contract_type_group,
        activated_at,
        deactivated_at
    from {{ ref('int_all_contracts_activity') }}
)

select *
from final
