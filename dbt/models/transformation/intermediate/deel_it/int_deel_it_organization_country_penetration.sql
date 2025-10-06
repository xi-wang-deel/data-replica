-- int_deel_it_organization_country_penetration

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with org_country_counts as (

    select
        organization_id,
        count_contract_countries
    from {{ ref('int_deel_it_organization_country_counts') }}

),

countries_with_staff as (

    select
        organization_id,
        max(
            cast(
                left(number_of_countries_staff_is_based_in, 1)
                as integer
            )
        ) as num_countries
    from {{ ref('int_deel_it_leads') }}
    where number_of_countries_staff_is_based_in is not null
    group by organization_id

),

final as (

    select
        org_country_counts.organization_id,
        case
            when org_country_counts.count_contract_countries > countries_with_staff.num_countries
                then 'Contract Countries >= Declared Countries'
            when org_country_counts.count_contract_countries = countries_with_staff.num_countries
                then 'Contract Countries = Declared Countries'
            when org_country_counts.count_contract_countries < countries_with_staff.num_countries
                then 'Contract Countries < Declared Countries'
        end as country_penetration
    from org_country_counts
        inner join countries_with_staff
            on org_country_counts.organization_id = countries_with_staff.organization_id

)

select * from final
