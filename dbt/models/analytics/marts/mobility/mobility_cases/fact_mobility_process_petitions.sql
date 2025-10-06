-- fact_mobility_process_petitions

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'petition_exhibit_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['pet.petition_id', 'p_ex.petition_exhibit_id']) }} as unique_key,
        pet.petition_id,
        pet.s3_file_id,
        pet.process_id,
        pet.name,
        pet.address,
        pet.classification_description,

        -- exhibit data

        p_ex.petition_exhibit_id,
        p_ex.summary as exhibit_summary,
        p_ex.position as exhibit_position,

        -- booleans

        pet.is_manually_uploaded,
        pet.finished_ai_check,
        p_ex.petition_exhibit_id is not null as petition_has_exhibit,
        pet.s3_file_id is not null as petition_has_file,

        -- timestamps

        pet.created_at,
        pet.updated_at,
        pet.deleted_at

    from
        {{ ref('stg_deel_mobility__petitions') }} as pet
        left join {{ ref('stg_deel_mobility__petition_exhibits') }} as p_ex
            on pet.petition_id = p_ex.petition_id
)

select *
from final
