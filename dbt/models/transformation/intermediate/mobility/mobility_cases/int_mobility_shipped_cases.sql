-- int_mobility_shipped_cases

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'case_shipment_id',
    tags = ['hourly', 'mobility']
  )
}}

with shipped_at as (

    select
        ip.case_id,
        ae.process_id,
        ae.created_at as shipped_at,
        a.type,
        pa.name
    from {{ ref('int_mobility_activity_events') }} as ae
        left join {{ ref('stg_deel_mobility__processes') }} as ip
            on ae.process_id = ip.process_id
        left join {{ ref('stg_deel_mobility__agents') }} as a
            on ae.external_profile_id = a.public_profile_id
        left join {{ ref('int_profile') }} as pa
            on a.public_profile_id = pa.profile_uuid
    where
        ae.friendly_name = 'Application Shipping'
        and ae.resource = 'PROCESS'
),

assignment as (

    select
        ip.case_id,
        ae.process_id,
        ae.created_at,
        coalesce(ae.agent_full_name, ae.prev_agent_full_name) as assignee
    from {{ ref('int_mobility_activity_events') }} as ae
        left join {{ ref('stg_deel_mobility__processes') }} as ip
            on ae.process_id = ip.process_id
    where
        ae.resource = 'CASE_TEAM'
        and
        ae.agent_type = 'PARALEGAL'

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['sa.case_id','sa.process_id','sa.shipped_at']) }} as case_shipment_id,
        sa.case_id,
        sa.process_id,
        sa.shipped_at,
        p.rfe_deadline_date is not null as has_rfe,
        coalesce(sa.name, ass.assignee) as shipped_by
    from
        shipped_at as sa
        left join assignment as ass
            on
                sa.case_id = ass.case_id
                and sa.shipped_at > ass.created_at
        left join {{ ref('stg_deel_mobility__processes') }} as p
            on sa.process_id = p.process_id
    qualify row_number() over (partition by sa.process_id, sa.shipped_at order by ass.created_at desc) = 1
)

select *
from final
