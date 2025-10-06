-- int_deel_it_rental_contracts_initial_term

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id as contract_id,
        coalesce(
            cast(
                substring(
                    rental_term,
                    1,
                    position('_' in rental_term) - 1
                )
                as int
            ),
            1
        ) as initial_rental_term
    from {{ ref('stg_deel_it_public__contracts') }}
    where
        rental_term is not null
        and length(rental_term) > 0

)

select *
from final
