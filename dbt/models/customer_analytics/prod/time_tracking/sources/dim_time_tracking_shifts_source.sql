-- dim_time_tracking_shifts_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_time_tracking',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with worker_contracts as (

    select *
    from {{ source('int_ddd_people', 'ddd_int_worker_contracts') }}

),

latest_approval as (

    select *
    from {{ ref('stg_deel_time_tracking__shift_state_transitions') }} -- todo: change to estuary stream once raw table is loaded to snowflake
    where to_state = 'APPROVED'
    qualify row_number() over (partition by shift_id order by created_at desc) = 1

),

final as (

    select
        s.shift_id,
        s.hourly_report_id,
        c.organization_uuid as organization_id,
        c.legal_entity_id,
        c.contract_oid as contract_id,
        w.deel_people_id,
        w.group_id,
        w.worker_id,
        w.preferred_full_name as worker_name,
        w.email,
        c.contract_type,
        (case when (c.is_hourly_compensation) then 'hourly' else 'salaried' end) as employee_type,
        c.contract_country_code,
        c.group_name,
        le.name as legal_entity_name,
        s.shift_date_utc_start_at as shift_start_date,
        s.shift_description as description,
        dayname(s.shift_date_utc_start_at) as weekday, --example monday, thursday...
        s.shift_start_at,
        s.shift_end_at,
        s.shift_total_hours,
        s.shift_total_break,
        s.shift_worked_hours,
        hrrp.title as project_name,
        s.shift_type,
        s.submit_type,
        coalesce(hr1.status::text, s.time_sheet_status::text) as status,
        s.shift_created_at,
        coalesce(hr1.reviewed_at, sst.created_at) as approved_at,
        coalesce(
            hr1_profile.name, sst_profile.name, concat_ws(' ', sst_hris_profile.first_name, sst_hris_profile.middle_name, sst_hris_profile.last_name)
        ) as approved_by
    from {{ ref('stg_deel_time_tracking__shifts') }} as s -- todo: change to estuary stream once raw table is loaded to snowflake
        inner join worker_contracts as c
            on s.contract_id = c.contract_oid
        inner join {{ source('int_ddd_people', 'ddd_int_workers') }} as w
            on c.hris_profile_id = w.hris_profile_id
        left join {{ ref('stg_deel_public_stream__legalentities') }} as le
            on c.legal_entity_id = le.public_id
        left join latest_approval as sst
            on s.shift_id = sst.shift_id
        left join {{ ref('stg_deel_public_stream__profile') }} as sst_profile
            on
                sst.created_by_profile_id = sst_profile.profile_id
                and sst.profile_type = 'PROFILE'
        left join {{ ref('stg_deel_public_stream__hris_profiles') }} as sst_hris_profile
            on
                sst.created_by_profile_id = sst_hris_profile.hris_profile_id
                and sst.profile_type = 'HRIS_PROFILE'

        -- There's an extremely rare edge case where the reviewer_profile_id and reviewed_at are not accurate.
        -- To fix this, use profileid and createdat from public.hourlyreportprofiles, qualifying to get only the most recently created_at.
        left join {{ ref('stg_deel_public_stream__hourly_report') }} as hr1
            on
                s.hourly_report_id = hr1.hourly_report_uuid
                and c.contract_type = 'pay_as_you_go_time_based'
        left join {{ ref('stg_deel_public_stream__hourly_report_presets') }} as hrp
            on hr1.hourly_report_preset_id = hrp.hourly_report_preset_id
        left join {{ ref('stg_deel_public_stream__hourly_report_root_presets') }} as hrrp
            on hrp.hourly_report_root_preset_id = hrrp.hourly_report_root_preset_id
        left join {{ ref('stg_deel_public_stream__profile') }} as hr1_profile
            on hr1.reviewer_profile_id = hr1_profile.profile_id

    where

        lower(coalesce(hr1.status::text, s.time_sheet_status::text)) in (
            'approved',
            'pending_approval',
            'created',
            'partially_approved',
            'pending',
            'paid',
            'approved',
            'processing',
            'declined',
            'not_payable',
            'new'
        )

)

select *
from final
