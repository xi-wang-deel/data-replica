-- gainsight_profiles

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'gainsight',
    tags = ['daily']
) }}


with source_with_active_flag as (
    select
        *,
        boolor_agg(dbt_valid_to is null) over (partition by profile_key) as has_active_record
    from {{ ref('export__gainsight_profiles_snapshot') }}
),

active_records as (
    select *
    from source_with_active_flag
    where dbt_valid_to is null
),

hard_deletes as (
    select *
    from source_with_active_flag
    where has_active_record = false
    qualify row_number() over (partition by profile_key order by dbt_valid_to desc) = 1
),

unioned_profiles as (
    select
        *,
        null as deleted_at
    from active_records

    union all

    select
        *,
        dbt_valid_to as deleted_at
    from hard_deletes

),

final as (
    select
        profile_key,
        profile_id,
        organization_id,
        profile_name,
        profile_type,
        count_total_contracts_active,
        count_eor_contracts_active,
        count_milestone_contracts_active,
        count_fixed_contracts_active,
        count_payg_contracts_active,
        count_shielded_contracts_active,
        greatest(deleted_at, dbt_valid_from) as updated_at,
        deleted_at
    from unioned_profiles
)

select *
from final
