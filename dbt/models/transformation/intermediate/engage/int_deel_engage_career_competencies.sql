-- int_deel_engage_career_competencies

{{ config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
) }}

with role_card as (
    select distinct
        role_card_id,
        competency_id
    from {{ ref('stg_deel_engage__role_card_competencies') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['comp.competency_id','rcc.role_card_id']) }} as unique_key,
        comp.competency_id,
        rcc.role_card_id::varchar as role_card_id,
        comp.company_id,
        comp.competency_title,
        comp.created_at,
        comp.updated_at
    from {{ ref('stg_deel_engage__competencies') }} as comp
        inner join role_card as rcc
            on comp.competency_id = rcc.competency_id
)

select * from final
