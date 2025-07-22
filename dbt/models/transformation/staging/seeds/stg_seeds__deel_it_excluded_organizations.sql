-- stg_seeds__deel_it_excluded_organizations

{{ config(
    materialized = 'view',
    schema = 'seeds',
    tags = ['bi_daily']
) }}

with final as (

    select
        organization_id,
        exclusion_reason
    from {{ ref('excluded_organizations') }}

)

select * from final
