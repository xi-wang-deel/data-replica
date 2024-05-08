--int_contract_terminations.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with

contracts as (

    select *
    from {{ ref('stg_deel_public__contract') }}

),

ic_eor_and_peo as (

    select
        t.contract_termination_id as termination_id,
        t.termination_reason_id,
        t.contract_id,
        'ic' as contract_type_main,
        t.termination_reason,
        t.termination_type,
        t.description as termination_description,
        t.is_addressable as is_termination_addressable,
        t.created_at as termination_created_at,
        t.updated_at as termination_updated_at,
        coalesce(c.completed_at, c.completion_date)::date as termination_end_date
    from {{ ref('int_ic_contract_terminations') }} as t
        left join contracts as c
            on t.contract_id = c.contract_id

    union all

    select
        termination_id,
        null as termination_reason_id,
        contract_id,
        'eor' as contract_type_main,
        initcap(replace(request_step__reason, '_', ' ')) as termination_reason,
        type as termination_type,
        request_step__reason_detail as termination_description,
        is_addressable as is_termination_addressable,
        created_at as termination_created_at,
        updated_at as termination_updated_at,
        end_date::date as termination_end_date
    from {{ ref('int_eor_termination_flows') }}
    where status != 'CANCELLED'

    union all

    select
        t.peo_employee_termination_id as termination_id,
        null as termination_reason_id,
        c.deel_contract_id as contract_id,
        'peo' as contract_type_main,
        t.reason as termination_reason,
        t.type as termination_type,
        null as termination_description,
        null as is_termination_addressable,
        t.created_at as termination_created_at,
        t.updated_at as termination_updated_at,
        t.desired_contract_end_date as termination_end_date
    from {{ ref('stg_deel_peo__peo_employee_terminations') }} as t
        inner join {{ ref('stg_deel_peo__peo_contracts') }} as c
            on t.peo_contract_id = c.id

),

hris_generic as (

    select
        t.termination_id,
        t.termination_reason_id,
        t.contract_id,
        c.contract_type_main,
        htr.termination_reason,
        t.type as termination_type,
        null as termination_description,
        null as is_termination_addressable,
        t.created_at as termination_created_at,
        t.updated_at as termination_updated_at,
        t.last_date_of_work::date as termination_end_date,
        -- Assign numeric values to each status for the purpose of ordering
        case
            when t.status = 'EXECUTED' then 0
            when t.status = 'PENDING' then 1
            when t.status = 'REQUESTED' then 2
            else 3
        end as status_custom_order
    from {{ ref('stg_deel_public__hris_termination_details') }} as t
        left join {{ ref('stg_deel_public__hris_termination_reasons') }} as htr
            on t.termination_reason_id = htr.termination_reason_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on t.contract_id = c.contract_id
    where t.status != 'CANCELED'
    qualify row_number() over (partition by t.contract_id order by status_custom_order) = 1

),

final as (

    select
        termination_id,
        termination_reason_id,
        contract_id,
        contract_type_main,
        termination_reason,
        termination_type,
        termination_description,
        is_termination_addressable,
        termination_created_at,
        termination_updated_at,
        termination_end_date
    from ic_eor_and_peo

    union all

    select
        hris.termination_id,
        hris.termination_reason_id,
        hris.contract_id,
        hris.contract_type_main,
        hris.termination_reason,
        hris.termination_type,
        hris.termination_description,
        hris.is_termination_addressable,
        hris.termination_created_at,
        hris.termination_updated_at,
        hris.termination_end_date
    from hris_generic as hris
        left join ic_eor_and_peo
            on hris.contract_id = ic_eor_and_peo.contract_id
    where ic_eor_and_peo.contract_id is null

)

select *
from final
