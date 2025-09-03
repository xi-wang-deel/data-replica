-- int_mobility_vendor_cases

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'vendor_case_id',
    tags = ['daily', 'mobility']
  )
}}

with vendor_cases as (
    select
        vendor_case_id,
        vendor_id,
        case_id,
        parse_json(process_ids)[0]::string as process_id,
        status,
        rejection_reason,
        rejection_details,
        sla_notification_status,
        expected_completion_date,
        note,
        created_at,
        updated_at
    from {{ ref('stg_deel_mobility_stream__vendor_cases') }}

    qualify row_number() over (partition by case_id order by created_at desc) = 1

),

accepted_events as (
    select
        process_id,
        min(created_at) as first_accepted_at
    from {{ ref('int_mobility_activity_events') }}
    where
        resource = 'VENDOR_PORTAL'
        and action = 'CASE_ACCEPTED'
    group by process_id
),

final as (
    select
        vc.vendor_case_id,
        vc.vendor_id,
        vc.case_id,
        vc.process_id,
        vc.status as vendor_case_current_status,
        iff(ae.process_id is not null, ae.first_accepted_at, null) as case_accepted_at,
        abs(datediff('hour', ae.first_accepted_at, vc.created_at)) as hours_accepted_since_assigning,
        iff(abs(datediff('hour', ae.first_accepted_at, vc.created_at)) <= 24, true, false) as case_accepted_within_sla,
        vc.rejection_reason,
        vc.rejection_details,
        vc.sla_notification_status,
        vc.expected_completion_date,
        vc.note,
        vc.created_at as vendor_case_created_at,
        vc.updated_at as vendor_case_updated_at

    from vendor_cases as vc
        left join accepted_events as ae
            on vc.process_id = ae.process_id
)

select * from final
