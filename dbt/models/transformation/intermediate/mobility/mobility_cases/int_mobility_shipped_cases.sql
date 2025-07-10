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
        ae.updated_at as shipped_at,
        a.type,
        pa.name
    from {{ ref('stg_deel_mobility__activity_events') }} as ae
        left join {{ ref('stg_deel_mobility__processes') }} as ip
            on ae.process_id = ip.process_id
        left join {{ ref('stg_deel_mobility__agents') }} as a
            on ae.external_profile_id = a.public_profile_id
        left join {{ ref('int_profile') }} as pa
            on a.public_profile_id = pa.profile_uuid
    where
        ae.type = 'CM_PROCESS_STATUS'
        and
        ae.status = 'APPLICATION_SHIPPING'

    union all

    select
        ip.case_id,
        ae.process_id,
        ae.updated_at as shipped_at,
        a.type,
        pa.name
    from {{ ref('stg_deel_mobility__activity_events') }} as ae
        left join {{ ref('stg_deel_mobility__processes') }} as ip
            on ae.process_id = ip.process_id
        left join {{ ref('stg_deel_mobility__agents') }} as a
            on ae.external_profile_id = a.public_profile_id
        left join {{ ref('int_profile') }} as pa
            on a.public_profile_id = pa.profile_uuid
    where
        ae.action = 'STATUS_UPDATED'
        and
        ae.resource = 'PROCESS'
        and
        (
            ae.status = 'APPLICATION_SHIPPING'
            or
            ae.friendly_name = 'Application Shipping'
        )

),

assignment as (

    select
        ip.case_id,
        ae.process_id,
        ae.updated_at,
        coalesce(ae.agent_full_name, ae.prev_agent_full_name) as assignee
    from {{ ref('stg_deel_mobility__activity_events') }} as ae
        left join {{ ref('stg_deel_mobility__processes') }} as ip
            on ae.process_id = ip.process_id
    where
        ae.type = 'CASE_TEAM_CHANGE'
        and
        ae.details:agentType::varchar = 'PARALEGAL'

    union all

    select
        ip.case_id,
        ae.process_id,
        ae.updated_at,
        coalesce(ae.agent_full_name, ae.prev_agent_full_name) as assignee
    from {{ ref('stg_deel_mobility__activity_events') }} as ae
        left join {{ ref('stg_deel_mobility__processes') }} as ip
            on ae.process_id = ip.process_id
    where
        ae.action = 'UPDATED'
        and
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
        coalesce(iff(sa.type = 'PARALEGAL', sa.name, null), ass.assignee, sa.name) as shipped_by
    from
        shipped_at as sa
        left join assignment as ass
            on
                sa.case_id = ass.case_id
                and sa.shipped_at > ass.updated_at
        left join {{ ref('stg_deel_mobility__processes') }} as p
            on sa.process_id = p.process_id
    qualify row_number() over (partition by sa.process_id, sa.shipped_at order by ass.updated_at desc) = 1
)

select *
from final
