-- time_off_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'time_off_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly']
  )
}}


with time_off as (
    select *
    from {{ ref('stg_deel_time_off__time_offs') }}
),

time_off_types as (
    select *
    from {{ ref('stg_deel_time_off__time_off_types') }}
),

time_off_event_details as ( --creating a base table with key time off columns
    select
        t.time_off_id,
        e.time_off_event_id,
        tt.policy_id,
        t.status,
        t.description as time_off_description,
        t.start_date,
        t.end_date,
        t.contract_oid as time_off_contract_oid,
        tt.time_off_type,
        tt.can_allow_half_day as time_off_can_allow_half_day,
        tt.can_allow_unpaid_time_off as time_off_can_allow_unpaid_time_off,
        tt.requires_description as time_off_type_requires_description_for_time_off,
        tt.requires_attachment as requires_attachment_for_time_off,
        e.description,
        e.tracking_period,
        abs(t.amount) as time_off_request_amount,
        case when e.time_off_amount < 0 then e.time_off_amount else 0 end as time_off_granted_amount,
        e.event_date,
        t.created_at,
        t.updated_at,
        t.registered_by_icp_at
    from
        time_off as t
        left join {{ ref('stg_deel_time_off__events') }} as e
            on t.time_off_id = e.time_off_id
        left join time_off_types as tt
            on t.time_off_type_id = tt.id
),

time_off_profiles as ( --getting the time off profile columns
    select
        time_off_profile_id,
        organization_id,
        hris_profile_id,
        client_profile_id,
        coalesce(hris_profile_id, client_profile_id) as join_profile_id,
        coalesce(client_profile_id is not null, false) as is_client_profile,
        coalesce(hris_profile_id is not null, false) as is_hris_profile
    from {{ ref('stg_deel_time_off__profiles') }}
),

requester_profiles as ( --getting the requestor profile id
    select
        t.time_off_id,
        coalesce(bp.profile_id, p.client_profile_id)::int as requestor_profile_id,
        p.organization_id,
        p.is_client_profile,
        p.is_hris_profile
    from time_off as t
        left join time_off_profiles as p
            on t.requester_profile_id = p.time_off_profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on p.join_profile_id = hp.hris_profile_oid
        left join {{ ref('stg_deel_public__profile') }} as bp
            on hp.user_id = bp.user_id
),

recipient_profiles as ( --getting the recipient profile id
    select
        t.time_off_id,
        bpt.profile_id as recipient_profile_id,
        hpt.country as worker_country,
        bpt.profile_type,
        hpt.hris_profile_id,
        hpt.hris_profile_oid,
        row_number() over (partition by t.time_off_id order by bpt.profile_type desc) as rn
    from time_off as t
        left join time_off_profiles as pt
            on t.recipient_profile_id = pt.time_off_profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hpt
            on pt.hris_profile_id = hpt.hris_profile_oid
        left join {{ ref('stg_deel_public__profile') }} as bpt
            on
                hpt.user_id = bpt.user_id
                and bpt.profile_type != 'client' --client profiles cannot be recipients

),

policies as ( --getting the time off policy columns
    select
        tt.id,
        tt.policy_id,
        pa.policy_country
    from time_off_types as tt
        left join {{ ref('stg_deel_time_off__policies') }} as ps
            on tt.policy_id = ps.policy_id
        left join {{ ref('int_deel_time_off_policy_adopters') }} as pa
            on tt.policy_id = pa.policy_id
),

approvals as ( --getting the time off approval columns
    select
        t.time_off_id,
        ta.approval_rule_id,
        iff(t.status in ('APPROVED', 'USED'), ta.updated_at, null) as approved_at
    from time_off as t
        left join {{ ref('stg_deel_time_off__time_off_approvals') }} as ta
            on t.time_off_id = ta.time_off_id
),

time_off_details as ( --combining all tables from above
    select
        ed.time_off_id,
        ed.time_off_event_id,
        ed.policy_id,
        ed.status,
        ed.time_off_description,
        ed.start_date,
        ed.end_date,
        ed.time_off_type,
        ed.time_off_can_allow_half_day,
        ed.time_off_can_allow_unpaid_time_off,
        ed.time_off_type_requires_description_for_time_off,
        ed.requires_attachment_for_time_off,
        ed.description,
        ed.tracking_period,
        ed.time_off_request_amount,
        ed.time_off_granted_amount,
        ed.event_date,
        ed.created_at,
        ed.updated_at,
        ed.registered_by_icp_at,
        rp.requestor_profile_id,
        rp.organization_id,
        rp.is_client_profile,
        rp.is_hris_profile,
        rcp.worker_country,
        rcp.profile_type,
        rcp.recipient_profile_id,
        rcp.hris_profile_id,
        coalesce(ed.time_off_contract_oid, wa.contract_oid) as contract_oid,
        p.policy_country,
        a.approval_rule_id,
        a.approved_at
    from time_off_event_details as ed
        left join requester_profiles as rp
            on ed.time_off_id = rp.time_off_id
        left join recipient_profiles as rcp
            on ed.time_off_id = rcp.time_off_id
        left join policies as p
            on ed.policy_id = p.policy_id
        left join approvals as a
            on ed.time_off_id = a.time_off_id
        left join {{ ref('int_time_off_policy_profile_contract') }} as wa
            on
                ed.policy_id = wa.policy_id
                and rcp.hris_profile_oid = wa.hris_profile_oid
),

pre_final as ( --adding in hris and public contract details
    select
        tod.*,
        ihr.name as hris_relationship,
        pc.contract_type,
        to_timestamp_ntz(convert_timezone(pc.timezone, tod.start_date)) as time_off_start_timezone,
        to_timestamp_ntz(convert_timezone(pc.timezone, tod.end_date)) as time_off_end_timezone,
        coalesce(time_off_start_timezone, time_off_end_timezone) as time_off_start_end_timezone
    from time_off_details as tod
        left join {{ ref('int_deel_hr__hris_relationships') }} as ihr
            on
                tod.recipient_profile_id = ihr.child_profile_id
                and tod.requestor_profile_id = ihr.parent_profile_id
        left join {{ ref('stg_deel_public__contract') }} as pc
            on tod.recipient_profile_id = pc.contractor_profile_id
    qualify row_number() over (partition by tod.time_off_id order by tod.profile_type desc) = 1
),

final as (
    select
        --IDs
        time_off_id,
        time_off_event_id,
        policy_id,
        approval_rule_id,
        organization_id,
        requestor_profile_id,
        recipient_profile_id,
        hris_profile_id,
        contract_oid,

        --strings
        status,
        time_off_description,
        time_off_type,
        description,
        worker_country,
        policy_country,
        contract_type,
        hris_relationship,
        profile_type,

        --numerics
        time_off_request_amount,
        time_off_granted_amount,

        --booleans
        time_off_can_allow_half_day,
        time_off_can_allow_unpaid_time_off,
        time_off_type_requires_description_for_time_off,
        requires_attachment_for_time_off,
        is_client_profile,
        is_hris_profile,

        --dates
        start_date,
        end_date,
        registered_by_icp_at,

        --timestamps
        tracking_period,
        event_date,
        created_at,
        updated_at,
        approved_at,
        time_off_start_timezone,
        time_off_end_timezone,
        time_off_start_end_timezone
    from pre_final
)

select *
from final
