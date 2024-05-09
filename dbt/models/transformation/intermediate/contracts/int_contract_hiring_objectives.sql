-- int_contract_hiring_objectives.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}

with ic_hiring_objectives as (

    select
        ic_contract_id as contract_id,
        hiring_objective,
        hiring_objective_details
    from {{ ref('stg_deel_public__ic_contract_hiring_objectives') }}

),

eor_hiring_objectives as (

    select
        ec.contract_id,
        obj.hiring_objective,
        obj.hiring_objective_details
    from {{ ref('stg_deel_public__eor_contract_hiring_objectives') }} as obj
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on obj.eor_contract_id = ec.eor_contract_id

),

final as (

    select
        contract_id,
        hiring_objective,
        hiring_objective_details
    from ic_hiring_objectives

    union all

    select
        contract_id,
        hiring_objective,
        hiring_objective_details
    from eor_hiring_objectives

)

select *
from final
