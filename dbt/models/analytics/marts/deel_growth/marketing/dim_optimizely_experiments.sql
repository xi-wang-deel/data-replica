-- dim_optimizely_experiments

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'growth',
    tags = ['daily']
) }}

with final as (

    select
        unique_key,
        optimizely_experiment_id,
        optimizely_variation_id,
        profile_id,
        profile_uuid,
        optimizely_experiment_name,
        optimizely_variation_name,
        profile_category,
        experiment_entry_at
    from {{ ref('int_optimizely_experiments') }}

)

select *
from final
