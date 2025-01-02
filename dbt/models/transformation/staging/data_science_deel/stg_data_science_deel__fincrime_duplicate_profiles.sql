-- stg_data_science_deel__fincrime_duplicate_profiles.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['profile_id', 'duplicate_id']) }} as unique_key,
        profile_id,
        duplicate_id,

        -- Strings

        -- Numbers
        similarity_significance,
        duplicate_id_count,
        profile_id_count,
        date_difference_hours,
        similarity_percentage,

        -- Booleans
        is_duplicate_id_verified,
        is_duplicate_id_deeler,
        duplicate_id_has_active_contract,
        is_profile_id_deeler,
        is_duplicate_id_blocked,
        is_profile_id_verified,
        is_same_user,
        is_profile_id_blocked,
        profile_id_has_active_contract,

        -- Timestamps
        saved_at::date as saved_at,

        -- Semi-structured
        criteria

    from {{ source('data_science', 'fincrime_duplicate_profiles') }}
)

select *
from final
