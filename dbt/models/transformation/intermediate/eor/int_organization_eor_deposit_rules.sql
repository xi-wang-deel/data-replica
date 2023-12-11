-- int_organization_eor_deposit_rules.sql

{{ config(
    materialized = 'table',
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select

        rules.eor_deposit_rule_id,
        rules.organization_id,
        org.name as organization_name,
        rules.country,
        rules.months as exception_months,
        rules.created_at as exception_added_at,
        count(distinct ec.eor_contract_id) as num_contracts
    from {{ ref('stg_deel_public__organization_eor_deposit_rules') }} as rules
        left join {{ ref('stg_deel_public__organizations') }} as org
            on rules.organization_id = org.organization_id
        left join {{ ref('int_eor_contracts') }} as ec
            on
                rules.organization_id = ec.organization_id
                and rules.country = ec.employment_country
                and rules.months = ec.deposit_months
    group by 1, 2, 3, 4, 5, 6

)

select

    -- Primary Key
    eor_deposit_rule_id,

    -- IDs
    organization_id,

    -- Strings
    organization_name,
    country,

    -- Numerics
    exception_months,
    num_contracts,

    --Timestamps
    exception_added_at

from final
