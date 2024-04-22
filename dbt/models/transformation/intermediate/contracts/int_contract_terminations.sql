-- int_contract_terminations.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with

ic_and_eor as (

    select
        t.contract_id,
        'ic' as contract_type_main,
        t.termination_reason,
        t.description as termination_description,
        t.is_addressable as is_termination_addressable,
        t.created_at as termination_created_at,
        t.updated_at as termination_updated_at,
        coalesce(c.completed_at, c.completion_date)::date as termination_end_date
    from {{ ref('int_ic_contract_terminations') }} as t
        left join {{ ref('stg_deel_public__contract') }} as c
            on t.contract_id = c.contract_id

    union all

    select
        contract_id,
        'eor' as contract_type_main,
        initcap(replace(request_step__reason, '_', ' ')) as termination_reason,
        request_step__reason_detail as termination_description,
        is_addressable as is_termination_addressable,
        created_at as termination_created_at,
        updated_at as termination_updated_at,
        end_date::date as termination_end_date
    from {{ ref('int_eor_termination_flows') }}
    where status != 'CANCELLED'

),

hris_generic as (

    select
        t.contract_id,
        c.contract_type_main,
        htr.termination_reason,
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
        contract_id,
        contract_type_main,
        termination_reason,
        termination_description,
        is_termination_addressable,
        termination_created_at,
        termination_updated_at,
        termination_end_date
    from ic_and_eor

    union all

    select
        hris.contract_id,
        hris.contract_type_main,
        hris.termination_reason,
        hris.termination_description,
        hris.is_termination_addressable,
        hris.termination_created_at,
        hris.termination_updated_at,
        hris.termination_end_date
    from hris_generic as hris
        left join ic_and_eor
            on hris.contract_id = ic_and_eor.contract_id
    where ic_and_eor.contract_id is null

)

select *
from final
