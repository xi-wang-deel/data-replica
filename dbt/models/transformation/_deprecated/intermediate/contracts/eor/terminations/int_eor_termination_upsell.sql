-- int_eor_termination_upsell

{{
  config(
    materialized = 'table',
    unique_key = 'contract_oid',
    schema = 'eor',
    tags = ['hourly'],
    enabled = False
  )
}}

with booked_sales_call_successfully as (

    select

        'call_scheduled' as event_type,
        event_at,
        contract_oid,
        ending_type,
        ending_reason,
        ending_reason_detail,
        csm_call_time

    from {{ ref('stg_amplitude__events') }}
    where
        event_type = 'CSM Escalations - Successfully Book a Call'
        and contract_type = 'EOR'
    qualify row_number() over (partition by contract_oid order by event_at) = 1
),

skipped_call as (

    select

        'skipped_call' as event_type,
        event_at,
        contract_oid,
        ending_type,
        ending_reason,
        ending_reason_detail,
        null as csm_call_time

    from {{ ref('stg_amplitude__events') }}
    where
        event_type = 'CSM Escalations - Book a Call with CSM Agent in Termination request'
        and contract_type = 'EOR'
        and contract_oid not in (select contract_oid from booked_sales_call_successfully)
    qualify row_number() over (partition by contract_oid order by event_at) = 1
),

final as (

    select *
    from booked_sales_call_successfully
    union all
    select *
    from skipped_call

)

select *
from final
