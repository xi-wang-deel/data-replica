-- int_organization_eor_deposit_rules.sql

{{ config(
    materialized = 'table',
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with organizations as (
    select
        o.organization_id,
        c.employment_country,
        o.eor_deposit_months,
        o.created_at,
        count(*) as num_contracts
    from {{ ref('int_eor_contracts') }} as c
        left join {{ ref('stg_deel_public__organizations') }} as o
            on o.organization_id = c.organization_id
    group by 1, 2, 3, 4
),

final as (
    select

        coalesce(rules.organization_id, o.organization_id) as organization_id,
        stg_o.name as organization_name,
        coalesce(rules.country, o.employment_country) as country,
        case
            when rules.months is not null then 'Country level'
            when o.eor_deposit_months is not null then 'Organization level'
        end as exception_type,
        coalesce(rules.months, o.eor_deposit_months) as exception_months,
        coalesce(o.num_contracts, 0) as num_contracts,
        coalesce(rules.created_at, o.created_at) as exception_added_at
    from {{ ref('stg_deel_public__organization_eor_deposit_rules') }} as rules
        full join organizations as o
            on
                o.organization_id = rules.organization_id
                and o.employment_country = rules.country
        left join {{ ref('stg_deel_public__organizations') }} as stg_o
            on stg_o.organization_id = rules.organization_id
    where
        coalesce(rules.months, o.eor_deposit_months) is not null

)

select

    -- Primary Key
    {{ dbt_utils.generate_surrogate_key(['organization_id', 'country']) }} as eor_deposit_unique_id,

    -- IDs
    organization_id,

    -- Strings
    organization_name,
    country,
    exception_type,

    -- Numerics
    exception_months,
    num_contracts,

    --Timestamps
    exception_added_at

from final
