--fincrime_duplicate_profiles_delta.sql

{{
    config(
    materialized = 'table',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_daily']
    )
}}

    select
            profile_id,
            duplicate_id,
            criteria,
            similarity_significance,
            similarity_percentage,
            date_difference_hours,
            is_same_user,
            is_profile_id_deeler,
            is_duplicate_id_deeler,
            is_profile_id_blocked,
            is_duplicate_id_blocked,
            is_profile_id_verified,
            is_duplicate_id_verified,
            profile_id_has_active_contract,
            duplicate_id_has_active_contract,
            profile_id_count,
            duplicate_id_count,
            saved_at
    from {{ source( 'machine_learning_analytics_deel', 'fincrime_duplicate_profiles') }}
    where saved_at >= '{{ var("start_date") }}'
        and saved_at < '{{ var("end_date") }}'
